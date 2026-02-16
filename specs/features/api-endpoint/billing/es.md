# Event Storming: Billing

## Actors

- **User** [人]: 管理訂閱與付款的用戶，透過前端發起結帳、查看帳單
- **Stripe** [系統]: Stripe 支付平台，透過 webhook 回呼通知付款結果與訂閱狀態變更

## Aggregates

### Subscription
> 用戶針對特定網站的付費訂閱記錄，追蹤付款狀態與週期

| 屬性 | 型別 | 說明 |
|------|------|------|
| id | String | 訂閱唯一識別碼 |
| stripeSubscriptionId | String | Stripe 訂閱 ID（唯一） |
| stripePriceId | String | Stripe 價格 ID |
| userId | String | 所屬用戶 ID |
| websiteId | String | 綁定的網站 ID（唯一，每個網站最多一筆訂閱） |
| status | SubscriptionStatus | 訂閱狀態（INCOMPLETE, TRIALING, ACTIVE, PAST_DUE, CANCELED, UNPAID, PAUSED） |
| currentPeriodStart | Timestamp | 當期開始時間 |
| currentPeriodEnd | Timestamp | 當期結束時間 |
| cancelAtPeriodEnd | Boolean | 是否在週期結束時取消 |
| canceledAt | Timestamp | 取消時間 |
| createdAt | Timestamp | 建立時間 |

### User（既有 Aggregate 擴充）
> 擴充用戶的計費相關屬性

| 屬性 | 型別 | 說明 |
|------|------|------|
| stripeCustomerId | String | Stripe 客戶 ID（唯一） |
| trialSitesAllowed | Integer | 允許的免費試用網站數（預設 1） |
| trialSitesUsed | Integer | 已使用的免費試用網站數（預設 0） |

### Website（既有 Aggregate 擴充）
> 擴充網站的訂閱與試用相關屬性

| 屬性 | 型別 | 說明 |
|------|------|------|
| isTrial | Boolean | 是否為試用網站（預設 false） |
| subscriptionStatus | WebsiteSubStatus | 網站訂閱狀態（NONE, TRIAL, TRIAL_EXPIRED, ACTIVE, PAST_DUE, CANCELED） |
| trialStartedAt | Timestamp | 試用開始時間 |
| trialEndsAt | Timestamp | 試用結束時間 |

## Commands

### CreateCheckoutSession
- **Actor**: User
- **Aggregate**: Subscription
- **Predecessors**: 無
- **參數**: priceId, websiteId（選填，用於綁定特定網站的訂閱）
- **Description**:
  - What: 用戶發起 Stripe 結帳流程，系統建立 Checkout Session 並回傳結帳頁面 URL
  - Why: 讓用戶可以透過 Stripe 安全地完成付款，訂閱網站托管服務
  - When: 用戶的免費試用額度已用完，需要付費建立新網站時；或試用到期後選擇付費續用

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 系統自動取得或建立用戶的 Stripe Customer（若 stripeCustomerId 不存在則建立）
- 前置（參數）:
  - priceId 必填，須為有效的 Stripe Price ID
- 後置（狀態）:
  - 回傳 Stripe Checkout Session URL
  - 用戶被導向 Stripe 結帳頁面
  - 實際的訂閱建立由 Stripe webhook（HandleCheckoutCompleted）處理

### CreateBillingPortalSession
- **Actor**: User
- **Aggregate**: Subscription
- **Predecessors**: 無
- **參數**: returnUrl（選填，預設導回帳單設定頁）
- **Description**:
  - What: 用戶開啟 Stripe Billing Portal，可在其中管理訂閱、更新付款方式、查看發票
  - Why: 讓用戶可以自助管理訂閱，無需聯繫客服
  - When: 用戶想要更改付款方式、取消訂閱、或查看帳單時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須有 Stripe Customer 記錄（stripeCustomerId 存在）
- 前置（參數）:
  - 無必填參數
- 後置（狀態）:
  - 回傳 Stripe Billing Portal URL
  - 用戶被導向 Stripe 管理頁面
  - 訂閱變更由 Stripe webhook 處理

### HandleCheckoutCompleted
- **Actor**: Stripe
- **Aggregate**: Subscription, User, Website
- **Predecessors**: CreateCheckoutSession
- **參數**: stripeEvent（Stripe checkout.session.completed 事件）
- **Description**:
  - What: Stripe 通知結帳完成，系統建立訂閱記錄、啟用網站的付費狀態
  - Why: 確認用戶已成功付款後，才正式啟用訂閱與網站服務
  - When: 用戶在 Stripe 結帳頁面完成付款後，Stripe 透過 webhook 回呼

#### Rules
- 前置（狀態）:
  - webhook 簽章驗證通過（防止偽造）
  - Checkout Session 必須存在且狀態為 complete
- 前置（參數）:
  - Stripe event type 必須為 checkout.session.completed
  - event payload 須包含 subscription ID 與 customer ID
- 後置（狀態）:
  - 建立 Subscription 記錄（status: ACTIVE）
  - 若 metadata 包含 websiteId，更新該網站的 subscriptionStatus 為 ACTIVE
  - 更新用戶的 plan 為 PAID
  - 儲存用戶的預設付款方式

### HandleSubscriptionUpdated
- **Actor**: Stripe
- **Aggregate**: Subscription, Website
- **Predecessors**: HandleCheckoutCompleted
- **參數**: stripeEvent（Stripe customer.subscription.updated 事件）
- **Description**:
  - What: Stripe 通知訂閱狀態變更（例如續費成功、付款失敗、取消排程），系統同步更新本地訂閱與網站狀態
  - Why: 保持系統的訂閱狀態與 Stripe 同步，確保服務存取控制正確
  - When: 訂閱週期更新、付款方式變更、用戶在 Billing Portal 操作後

#### Rules
- 前置（狀態）:
  - webhook 簽章驗證通過
  - 對應的 Subscription 記錄必須存在
- 前置（參數）:
  - Stripe event type 必須為 customer.subscription.updated
- 後置（狀態）:
  - 更新 Subscription 的 status, currentPeriodStart, currentPeriodEnd, cancelAtPeriodEnd
  - 若訂閱綁定網站，同步更新 Website 的 subscriptionStatus
  - 狀態對應：ACTIVE → ACTIVE, PAST_DUE → PAST_DUE, CANCELED → CANCELED

### HandleSubscriptionDeleted
- **Actor**: Stripe
- **Aggregate**: Subscription, User, Website
- **Predecessors**: HandleCheckoutCompleted
- **參數**: stripeEvent（Stripe customer.subscription.deleted 事件）
- **Description**:
  - What: Stripe 通知訂閱已終止，系統標記訂閱為取消、降級用戶方案
  - Why: 當用戶取消訂閱或付款持續失敗時，系統需要正確反映服務狀態
  - When: 訂閱到期取消、用戶主動取消且週期結束、或 Stripe 因付款失敗終止訂閱

#### Rules
- 前置（狀態）:
  - webhook 簽章驗證通過
  - 對應的 Subscription 記錄必須存在
- 前置（參數）:
  - Stripe event type 必須為 customer.subscription.deleted
- 後置（狀態）:
  - Subscription status 更新為 CANCELED
  - 若訂閱綁定網站，Website 的 subscriptionStatus 更新為 CANCELED
  - 用戶 plan 降級為 FREE（若無其他有效訂閱）

## Read Models

### GetPricingPlans
- **Actor**: User
- **Aggregates**: 無（資料來自 Stripe API）
- **回傳欄位**: plans（每筆含 priceId, productName, amount, currency, interval）
- **Description**:
  - What: 查詢系統提供的付費方案與價格
  - Why: 讓用戶了解可選方案與費用，決定是否訂閱
  - When: 用戶瀏覽定價頁面、或免費額度用完被導向付費頁面時

#### Rules
- 前置（狀態）:
  - 無（公開端點，不需認證）
- 前置（參數）:
  - 無
- 後置（回應）:
  - 回傳所有有效的 Stripe Price 清單
  - 每筆包含：priceId, productName, amount（單位：分）, currency, interval（monthly）

### GetSubscription
- **Actor**: User
- **Aggregates**: Subscription
- **回傳欄位**: subscriptionId, status, priceId, currentPeriodStart, currentPeriodEnd, cancelAtPeriodEnd, websiteId
- **Description**:
  - What: 查詢用戶當前的訂閱狀態
  - Why: 讓用戶了解目前的訂閱方案、到期時間、是否即將取消
  - When: 用戶進入帳單設定頁面時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
- 前置（參數）:
  - 無
- 後置（回應）:
  - 回傳用戶的有效訂閱（status 為 ACTIVE, TRIALING, 或 PAST_DUE）
  - 若無有效訂閱，回傳 null

### GetInvoices
- **Actor**: User
- **Aggregates**: 無（資料來自 Stripe API）
- **回傳欄位**: invoices（每筆含 invoiceId, amount, currency, status, createdAt, pdfUrl）
- **Description**:
  - What: 查詢用戶的歷史發票清單
  - Why: 讓用戶可以查看付款記錄、下載發票
  - When: 用戶需要查看帳單紀錄或下載發票時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須有 Stripe Customer 記錄
- 前置（參數）:
  - limit 選填（預設 10，最多 100）
- 後置（回應）:
  - 回傳發票清單（依建立時間倒序）
  - 每筆包含：invoiceId, amount, currency, status, createdAt, pdfUrl

### CheckCanCreateWebsite
- **Actor**: User
- **Aggregates**: User, Website
- **回傳欄位**: canCreate, reason, trialSitesRemaining, requiresPayment, pricePerMonth
- **Description**:
  - What: 檢查用戶是否可以建立新網站，以及需要試用還是付費
  - Why: 前端需要在建立網站前判斷是否要導向付費流程
  - When: 用戶點擊「建立新網站」按鈕前

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
- 前置（參數）:
  - 無
- 後置（回應）:
  - 若 trialSitesUsed < trialSitesAllowed：canCreate=true, requiresPayment=false, trialSitesRemaining=剩餘數
  - 若 trialSitesUsed >= trialSitesAllowed：canCreate=true, requiresPayment=true, pricePerMonth=1500（分）
  - reason 說明判斷依據（例如「剩餘 1 個免費試用名額」或「免費額度已用完，需付費」）

### GetPaymentMethods
- **Actor**: User
- **Aggregates**: 無（資料來自 Stripe API）
- **回傳欄位**: paymentMethods（每筆含 id, brand, last4, expMonth, expYear, isDefault）
- **Description**:
  - What: 查詢用戶已儲存的付款方式（信用卡）
  - Why: 讓用戶管理付款方式，支援快速結帳（免重新輸入卡號）
  - When: 用戶進入付款設定頁面、或系統檢查是否可快速結帳時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須有 Stripe Customer 記錄
- 前置（參數）:
  - 無
- 後置（回應）:
  - 回傳用戶所有已儲存的付款方式（僅卡片類型）
  - 若無付款方式，回傳空清單

## Downstream Flows

| 觸發事件 | 流程 | 說明 |
|----------|------|------|
| CheckoutCompleted | 啟用網站訂閱 | Stripe 付款完成後，啟用訂閱與網站付費狀態 |
| SubscriptionDeleted | 降級用戶方案 | 訂閱終止後，用戶方案降回 FREE |
| TrialExpired | (待規劃) 試用到期處理 | 試用到期後的自動處理流程（通知、停用） |
