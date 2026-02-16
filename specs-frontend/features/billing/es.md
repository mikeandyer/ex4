# Frontend Event Storming: 帳務管理

## 參考資源
- API 規範：specs/api.yml
- 實體規範：specs/erm.dbml

## UI Components

### PricingCard
> 顯示單一方案的價格、功能與結帳按鈕。

| 屬性 | 型別 | 說明 |
|------|------|------|
| priceId | string | Stripe 價格 ID |
| productName | string | 方案名稱 |
| amount | integer | 價格（以分為單位） |
| currency | string | 幣別代碼（例如 usd） |
| interval | string | 計費週期（例如 monthly） |

| 視覺狀態 | 說明 |
|----------|------|
| default | 顯示方案名稱、格式化價格、結帳按鈕 |
| loading | 結帳按鈕停用並顯示旋轉圖示（建立 session 中） |

### SubscriptionStatusCard
> 顯示目前訂閱狀態及管理選項。

| 屬性 | 型別 | 說明 |
|------|------|------|
| subscriptionId | string | 訂閱 ID |
| status | SubscriptionStatus | 目前狀態（ACTIVE, TRIALING, PAST_DUE, CANCELED） |
| priceId | string | 訂閱的方案 ID |
| currentPeriodEnd | timestamp | 目前計費週期結束日 |
| cancelAtPeriodEnd | boolean | 是否在週期結束時取消 |

| 視覺狀態 | 說明 |
|----------|------|
| ACTIVE | 綠色標籤「啟用中」，顯示續約日期，「管理」按鈕 |
| TRIALING | 藍色標籤「試用中」，顯示試用結束日期 |
| PAST_DUE | 橘色標籤「逾期未付」，顯示警告訊息 |
| CANCELED | 灰色標籤「已取消」，顯示到期日 |
| none | 無訂閱，顯示「選擇方案」提示 |

### InvoiceList
> 過去帳單的列表，附下載連結。

| 屬性 | 型別 | 說明 |
|------|------|------|
| invoices | Invoice[] | 帳單記錄陣列 |

| 視覺狀態 | 說明 |
|----------|------|
| default | 帳單表格，含日期、金額、狀態、PDF 連結 |
| empty | 「尚無帳單記錄」訊息 |
| loading | 骨架表格列 |

### PaymentMethodCard
> 顯示已儲存的付款方式（信用卡）。

| 屬性 | 型別 | 說明 |
|------|------|------|
| brand | string | 卡片品牌（Visa, Mastercard 等） |
| last4 | string | 末四碼 |
| expMonth | integer | 到期月份 |
| expYear | integer | 到期年份 |
| isDefault | boolean | 是否為預設付款方式 |

| 視覺狀態 | 說明 |
|----------|------|
| default | 顯示卡片圖示、品牌、末四碼、到期日 |
| is-default | 顯示「預設」標籤 |

## User Interactions

### StartCheckout
- **Page**: 方案定價
- **Component**: PricingCard
- **API Call**: POST /billing/checkout-sessions（from api.yml）
- **Predecessors**: 無
- **Description**:
  - What: 用戶選擇方案後被導向 Stripe Checkout 完成付款
  - Why: 訂閱付費方案以解鎖更多功能
  - When: 用戶在方案卡片上點擊「訂閱」

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
- 前置（輸入驗證）:
  - priceId 必須有效（從顯示的方案中選取）
- 後置（視覺回饋）:
  - 成功時：結帳按鈕顯示載入狀態，準備導向
  - 失敗（400）：顯示錯誤「無效的定價方案」
- 後置（導航/狀態）:
  - 成功時：用戶被導向 Stripe Checkout URL（外部頁面）

### OpenBillingPortal
- **Page**: 帳務總覽
- **Component**: SubscriptionStatusCard
- **API Call**: POST /billing/portal-sessions（from api.yml）
- **Predecessors**: 無
- **Description**:
  - What: 用戶開啟 Stripe Billing Portal 管理訂閱、更新付款方式或取消
  - Why: 讓用戶透過 Stripe 自助管理帳務，無需在應用內逐一處理
  - When: 用戶在帳務總覽頁點擊「管理訂閱」

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 用戶必須有 Stripe 客戶記錄
- 前置（輸入驗證）:
  - 無
- 後置（視覺回饋）:
  - 成功時：按鈕顯示載入狀態，準備導向
  - 無帳務帳號（403）：顯示錯誤「找不到帳務帳號」
- 後置（導航/狀態）:
  - 成功時：用戶被導向 Stripe Billing Portal URL（外部頁面）

## Page Views

### PricingPlansPage
- **Route**: /billing/pricing
- **Components**: PricingCard
- **API Calls**: GET /billing/prices（from api.yml）
- **Description**:
  - What: 顯示平台提供的所有定價方案
  - Why: 讓用戶比較方案並選擇訂閱
  - When: 用戶導航至定價頁面（無需登入即可瀏覽）

#### Rules
- 前置（頁面狀態）:
  - 無（公開頁面，不需認證）
- 後置（視覺回饋）:
  - 顯示 PricingCard 列表，含方案詳情
  - 取得方案中：顯示載入狀態

### BillingDashboardPage
- **Route**: /billing
- **Components**: SubscriptionStatusCard, InvoiceList, PaymentMethodCard
- **API Calls**: GET /billing/subscription, GET /billing/invoices, GET /billing/payment-methods（from api.yml）
- **Description**:
  - What: 顯示用戶目前的訂閱狀態、帳單紀錄與已儲存的付款方式
  - Why: 提供一個集中管理帳務資訊的頁面
  - When: 用戶導航至帳務區域

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
- 後置（視覺回饋）:
  - 顯示 SubscriptionStatusCard（無訂閱時顯示「尚無訂閱」）
  - 顯示 InvoiceList（無帳單時顯示空狀態）
  - 顯示 PaymentMethodCard（無付款方式時顯示空狀態）
  - 取得資料中：顯示載入狀態
