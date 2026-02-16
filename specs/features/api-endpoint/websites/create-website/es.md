# Event Storming: 部署網站（系統自動流程）

- **觸發來源**: [CreateWebsite](../es.md) → WebsiteCreated 事件

## Actors

- **System** [系統]: 自動化部署流程的執行者，由 WebsiteCreated 事件觸發

## Aggregates

### Website
> 被部署的網站實體（定義於[根 ES](../es.md)），部署過程中狀態與屬性會被更新

## Commands

### StartDeployment
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: 無
- **參數**: websiteId
- **Description**:
  - What: 系統接收 WebsiteCreated 事件，啟動部署流程
  - Why: 將網站從「已登記」狀態轉為「部署中」，開始實際的基礎設施配置
  - When: WebsiteCreated 事件觸發時

#### Rules
- 前置（狀態）:
  - Website 狀態必須為 PROVISIONING
- 前置（參數）:
  - websiteId 必須為有效的網站 ID
- 後置（狀態）:
  - Website 狀態從 PROVISIONING 變為 DEPLOYING
  - Website 的 currentStep 更新為 START_DEPLOYMENT
  - 記錄 deploymentStartedAt

### ProvisionInfrastructure
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: StartDeployment
- **參數**: websiteId, resourceSpec, infrastructureType
- **Description**:
  - What: 配置基礎設施資源（命名空間、運算資源、儲存空間）
  - Why: 為 WordPress 網站提供運行所需的基礎設施環境
  - When: StartDeployment 完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - Website 狀態必須為 DEPLOYING
  - Website 的 currentStep 必須為 START_DEPLOYMENT
- 前置（參數）:
  - websiteId 必須為有效的網站 ID（存在於系統中）
  - resourceSpec 必須包含 CPU、記憶體、儲存空間的具體配額
  - infrastructureType 必須為系統支援的類型（如 kubernetes）
- 後置（狀態）:
  - 記錄一筆部署日誌（step: PROVISION_INFRASTRUCTURE, status: completed）
  - Website 的 currentStep 更新為 PROVISION_INFRASTRUCTURE
  - Website 的 progressPercentage 更新至 25

### InstallWordPress
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: ProvisionInfrastructure
- **參數**: websiteId
- **部署策略（Strategy Pattern）**: 可替換的基礎設施方案，由配置決定
  - [Docker（MacBook）](install-wordpress/es.md) ← 目前使用
  - AWS（未來）
  - GKE（未來）
- **Description**:
  - What: 下載並安裝 WordPress 至已配置的基礎設施上
  - Why: 在基礎設施就緒後，部署 WordPress 軟體作為網站的核心應用
  - When: ProvisionInfrastructure 步驟完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - Website 狀態必須為 DEPLOYING
  - Website 的 currentStep 必須為 PROVISION_INFRASTRUCTURE
  - 基礎設施資源必須處於就緒狀態（可連線、可寫入）
- 前置（參數）:
  - websiteId 必須為有效的網站 ID，且該網站必須已關聯到已配置的基礎設施資源
- 後置（狀態）:
  - 記錄一筆部署日誌（step: INSTALL_WORDPRESS, status: completed）
  - Website 的 currentStep 更新為 INSTALL_WORDPRESS
  - Website 的 progressPercentage 更新至 50

### ConfigureWordPress
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: InstallWordPress
- **參數**: websiteId
- **Description**:
  - What: 設定 WordPress 管理員帳號、網站名稱、產業主題
  - Why: 完成 WordPress 的初始化設定，使網站具備可供用戶使用的基本配置
  - When: InstallWordPress 步驟完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - Website 狀態必須為 DEPLOYING
  - Website 的 currentStep 必須為 INSTALL_WORDPRESS
  - WordPress 實例必須處於運行中狀態（服務可連線）
  - 資料庫必須可連線（WordPress 配置需要寫入資料庫）
- 前置（參數）:
  - websiteId 必須為有效的網站 ID，且 Website 實體必須包含 name 與 industry 屬性（供配置使用）
- 後置（狀態）:
  - 記錄一筆部署日誌（step: CONFIGURE_WORDPRESS, status: completed）
  - Website 的 currentStep 更新為 CONFIGURE_WORDPRESS
  - Website 的 progressPercentage 更新至 75
  - Website 寫入 wpAdminUser（管理員帳號）與 wpAdminPassword（管理員密碼）

### ConfigureDNS
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: ConfigureWordPress
- **參數**: websiteId
- **DNS 策略（Strategy Pattern）**: 可替換的 DNS 基礎設施方案，由配置決定
  - [Cloudflare + Nginx（MacBook）](configure-dns/es.md) ← 目前使用
  - Route53 + ALB（AWS，未來）
  - Cloud DNS + Ingress（GKE，未來）
- **Description**:
  - What: 將子網域對應至部署完成的 WordPress 網站，建立 DNS 記錄
  - Why: 讓用戶可以透過自定義子網域存取其 WordPress 網站
  - When: ConfigureWordPress 步驟完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - Website 狀態必須為 DEPLOYING
  - Website 的 currentStep 必須為 CONFIGURE_WORDPRESS
  - Website 的 subdomain 屬性不可為空
- 前置（參數）:
  - websiteId 必須為有效的網站 ID，且 subdomain 不可與系統中已有的 DNS 記錄衝突
- 後置（狀態）:
  - 記錄一筆部署日誌（step: CONFIGURE_DNS, status: completed）
  - Website 的 currentStep 更新為 CONFIGURE_DNS
  - Website 的 progressPercentage 更新至 100
  - Website 狀態從 DEPLOYING 變為 ACTIVE
  - Website 寫入 wordpressUrl（WordPress 網站 URL）與 wpAdminUrl（管理後台 URL）
  - Website 記錄 deploymentCompletedAt
  - 觸發 DeploymentCompleted 事件（攜帶 websiteId、wordpressUrl、wpAdminUrl、wpAdminUser、wpAdminPassword、deploymentCompletedAt）

### HandleDeploymentFailure
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: 無（可在任何部署步驟失敗時觸發）
- **參數**: websiteId, failedStep, errorMessage
- **Description**:
  - What: 當任何部署步驟執行失敗時，系統記錄錯誤並將網站標記為部署失敗
  - Why: 確保部署失敗時系統狀態正確反映，並記錄錯誤資訊供用戶排查
  - When: 任何部署步驟（ProvisionInfrastructure、InstallWordPress、ConfigureWordPress、ConfigureDNS）執行失敗時

#### Rules
- 前置（狀態）:
  - Website 狀態必須為 DEPLOYING
- 前置（參數）:
  - websiteId 必須為有效的網站 ID
  - failedStep 必須為有效的部署步驟名稱
  - errorMessage 必須非空
- 後置（狀態）:
  - Website 狀態從 DEPLOYING 變為 FAILED
  - Website 寫入 errorMessage
  - Website 的 currentStep 更新為 failedStep
  - 記錄一筆部署日誌（step: <failedStep>, status: failed, message: <errorMessage>）

## Read Models

(無)

## 後置條件驗證對應

**本系統流程的所有後置條件皆透過父層 API 驗證，不使用內部狀態檢查。** 系統流程的 Feature File 在驗證後置條件時，使用「第二個 When」查詢父層 Read Model，確保系統寫入的狀態能正確透過 API 暴露。

| 後置條件 | 驗證方式（父層 API） |
|----------|---------------------|
| status 變化 | [GetWebsite](../es.md) → status 欄位 |
| currentStep 更新 | [GetWebsite](../es.md) → currentStep 欄位 |
| progressPercentage 更新 | [GetWebsite](../es.md) → progressPercentage 欄位 |
| deploymentStartedAt 記錄 | [GetWebsite](../es.md) → deploymentStartedAt 欄位 |
| deploymentCompletedAt 記錄 | [GetWebsite](../es.md) → deploymentCompletedAt 欄位 |
| wordpressUrl / wpAdminUrl 寫入 | [GetWebsite](../es.md) → wordpressUrl / wpAdminUrl 欄位 |
| wpAdminUser / wpAdminPassword 寫入 | [GetWebsite](../es.md) → wpAdminUser / wpAdminPassword 欄位 |
| errorMessage 寫入 | [GetWebsite](../es.md) → errorMessage 欄位 |
| 部署日誌記錄 | [GetWebsiteLogs](../es.md) → step, status, message, timestamp |

> **備註：** DeploymentCompleted 事件的觸發為實作層面的關注點，其攜帶的資料（websiteId、wordpressUrl、wpAdminUrl、wpAdminUser、wpAdminPassword、deploymentCompletedAt）皆已透過上述 API 欄位驗證涵蓋。
