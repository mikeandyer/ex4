# Frontend Event Storming: 網站管理

## 參考資源
- API 規範：specs/api.yml
- 實體規範：specs/erm.dbml

## UI Components

### WebsiteCard
> 在列表中顯示單一網站，呈現名稱與部署狀態。

| 屬性 | 型別 | 說明 |
|------|------|------|
| name | string | 網站名稱 |
| status | StatusType | 目前狀態（PROVISIONING, DEPLOYING, ACTIVE, FAILED, DELETED） |

| 視覺狀態 | 說明 |
|----------|------|
| default | 顯示名稱與狀態標籤 |
| PROVISIONING | 狀態標籤：黃色，文字「配置中」 |
| DEPLOYING | 狀態標籤：藍色帶旋轉圖示，文字「部署中」 |
| ACTIVE | 狀態標籤：綠色，文字「已啟用」 |
| FAILED | 狀態標籤：紅色，文字「失敗」 |

### CreateWebsiteForm
> 建立網站的表單，包含名稱、描述、產業欄位。

| 屬性 | 型別 | 說明 |
|------|------|------|
| name | string | 網站名稱輸入（必填，最多 100 字元） |
| description | string | 網站描述輸入（選填，3-100 字元） |
| industry | IndustryType | 產業下拉選單（api.yml 中定義的 18 種選項） |

| 視覺狀態 | 說明 |
|----------|------|
| idle | 表單欄位為空，提交按鈕啟用 |
| submitting | 提交按鈕停用並顯示旋轉圖示 |
| error | 顯示欄位層級的驗證錯誤訊息 |

### WebsiteDetail
> 網站的詳細檢視，根據狀態顯示不同資訊。

| 屬性 | 型別 | 說明 |
|------|------|------|
| id | string | 網站 ID |
| name | string | 網站名稱 |
| subdomain | string | 自動生成的子網域 |
| status | StatusType | 目前狀態 |
| currentStep | string | 目前部署步驟 |
| progressPercentage | integer | 部署進度 0-100 |
| wordpressUrl | string | WordPress 網站 URL（僅 ACTIVE） |
| wpAdminUrl | string | WordPress 管理後台 URL（僅 ACTIVE） |
| wpAdminUser | string | WordPress 管理員帳號（僅 ACTIVE） |
| wpAdminPassword | string | WordPress 管理員密碼（僅 ACTIVE） |
| linkedDomain | string | 綁定的自訂網域（僅 ACTIVE） |
| errorMessage | string | 錯誤訊息（僅 FAILED） |

| 視覺狀態 | 說明 |
|----------|------|
| PROVISIONING | 顯示進度條，目前步驟名稱 |
| DEPLOYING | 顯示進度條與百分比，目前步驟名稱 |
| ACTIVE | 顯示 WordPress URL、管理員帳密、綁定網域資訊 |
| FAILED | 顯示錯誤訊息，失敗的步驟名稱 |

### DeploymentProgress
> 顯示部署步驟與進度百分比的進度條。

| 屬性 | 型別 | 說明 |
|------|------|------|
| currentStep | string | 目前部署步驟名稱 |
| progressPercentage | integer | 進度 0-100 |

| 視覺狀態 | 說明 |
|----------|------|
| in-progress | 動態進度條，顯示步驟標籤 |
| completed | 進度條滿格，綠色 |
| failed | 進度條停在失敗處，紅色 |

## User Interactions

### CreateWebsite
- **Page**: 建立網站
- **Component**: CreateWebsiteForm
- **API Call**: POST /websites（from api.yml）
- **Predecessors**: 無
- **Description**:
  - What: 用戶填入網站名稱、描述、產業，提交表單建立新網站
  - Why: 讓用戶在平台上開始建立自己的網站
  - When: 用戶從網站列表點擊「建立網站」或導航至建立頁面

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 用戶必須在「建立網站」頁面
- 前置（輸入驗證）:
  - 名稱為必填
  - 名稱不可超過 100 字元
  - 描述若提供，須為 3-100 字元
  - 產業須為有效的 IndustryType
- 後置（視覺回饋）:
  - 成功時：顯示提示「網站建立成功」
  - 驗證失敗（400）：顯示欄位層級的錯誤訊息
  - 免費方案上限（403）：顯示錯誤「免費方案網站數量已達上限」
- 後置（導航/狀態）:
  - 成功時：用戶被導向該新網站的詳情頁面

### DeleteWebsite
- **Page**: 網站詳情
- **Component**: WebsiteDetail
- **API Call**: DELETE /websites/{website_id}（from api.yml）
- **Predecessors**: 無
- **Description**:
  - What: 用戶永久刪除一個網站及其所有資源
  - Why: 移除不再需要的網站
  - When: 用戶在網站詳情頁點擊「刪除」按鈕

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 用戶必須在網站詳情頁面
- 前置（輸入驗證）:
  - 無（website_id 來自 URL）
- 後置（視覺回饋）:
  - 成功時：顯示提示「網站已刪除」
  - 找不到（404）：顯示錯誤「找不到該網站」
- 後置（導航/狀態）:
  - 成功時：用戶被導向網站列表頁面

## Page Views

### WebsiteListPage
- **Route**: /websites
- **Components**: WebsiteCard
- **API Calls**: GET /websites（from api.yml）
- **Description**:
  - What: 顯示用戶擁有的所有網站列表
  - Why: 讓用戶總覽所有網站及其狀態
  - When: 用戶導航至網站管理區域

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
- 後置（視覺回饋）:
  - 有網站時：顯示 WebsiteCard 列表（名稱、狀態）
  - 無網站時：顯示空狀態提示

### CreateWebsitePage
- **Route**: /websites/new
- **Components**: CreateWebsiteForm
- **API Calls**: POST /websites, GET /websites/can-create（from api.yml）
- **Description**:
  - What: 顯示建立網站的表單
  - Why: 讓用戶填入建立網站所需的資訊
  - When: 用戶點擊「建立網站」按鈕或導航至 /websites/new

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
- 後置（視覺回饋）:
  - can_create=true 且 requires_payment=false：正常顯示表單
  - can_create=true 且 requires_payment=true：顯示表單並附帶付費提示
  - 檢查中：顯示載入狀態

### WebsiteDetailPage
- **Route**: /websites/:id
- **Components**: WebsiteDetail, DeploymentProgress
- **API Calls**: GET /websites/{website_id}（from api.yml）
- **Description**:
  - What: 顯示特定網站的詳細資訊
  - Why: 讓用戶監控部署進度及取得網站帳密
  - When: 用戶點擊網站卡片，或建立網站後被導向此頁

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 網站必須存在且屬於該用戶
- 後置（視覺回饋）:
  - PROVISIONING/DEPLOYING：顯示 DeploymentProgress，包含目前步驟與百分比
  - ACTIVE：顯示 WordPress URL、管理員帳密、綁定網域資訊
  - FAILED：顯示錯誤訊息與失敗步驟
  - 找不到（404）：顯示「找不到該網站」訊息
