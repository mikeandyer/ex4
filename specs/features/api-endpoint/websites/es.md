# Event Storming: Website Builder

## Actors

- **User** [人]: 建立與管理網站的用戶

## Aggregates

### Website
> 用戶建立的網站實體

| 屬性 | 型別 | 說明 |
|------|------|------|
| id | String | 網站唯一識別碼 |
| name | String | 網站名稱，必填，最多 100 字元 |
| description | String | 網站描述，若提供須至少 3 個字且最多 100 個字 |
| industry | IndustryType | 產業類別（共 18 種：Food & Beverage, Technology, Healthcare, Education, Retail, Professional Services, Real Estate, Beauty & Wellness, Travel & Hospitality, Creative & Design, Arts & Entertainment, Finance & Insurance, Construction, Nonprofit, Automotive, Sports & Fitness, Media & Publishing, Other） |
| subdomain | String | 自動生成的子網域 |
| status | StatusType | 網站狀態（PROVISIONING → DEPLOYING → ACTIVE / SUSPENDED / FAILED / DELETED） |
| currentStep | String | 目前部署步驟 |
| progressPercentage | Integer | 部署進度百分比（0-100） |
| wordpressUrl | String | WordPress 網站 URL（部署完成後） |
| wpAdminUrl | String | WP 管理後台 URL（部署完成後） |
| wpAdminUser | String | WP 管理員帳號（部署完成後） |
| wpAdminPassword | String | WP 管理員密碼（部署完成後） |
| linkedDomain | String | 綁定的自訂網域（選填） |
| errorMessage | String | 部署失敗時的錯誤訊息 |
| createdAt | Timestamp | 建立時間 |
| deploymentStartedAt | Timestamp | 部署開始時間 |
| deploymentCompletedAt | Timestamp | 部署完成時間 |

## Commands

### CreateWebsite
- **Actor**: User
- **Aggregate**: Website
- **Predecessors**: 無
- **參數**: name, description, industry
- **Description**:
  - What: 用戶建立一個新的 WordPress 網站，系統會自動配置並部署
  - Why: 讓用戶可以快速擁有自己的網站，無需手動設定伺服器
  - When: 用戶想要建立新網站時（例如：開始新業務、建立個人品牌）

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 免費方案用戶最多只能建立 1 個網站；建立第二個網站需付費
- 前置（參數）:
  - name 必填
  - name 最多 100 字元
  - description 若提供，須至少 3 個字且最多 100 個字
  - industry 若提供，須為 IndustryType 的有效值
- 後置（狀態）:
  - 網站建立成功，狀態為 PROVISIONING
  - 自動生成唯一的 subdomain
  - 觸發 WebsiteCreated 事件 → [系統自動部署流程](websites-system/es.md)

### PermanentlyDeleteWebsite
- **Actor**: User
- **Aggregate**: Website
- **Predecessors**: 無
- **參數**: websiteId
- **Description**:
  - What: 用戶永久刪除網站，移除所有託管資源
  - Why: 讓用戶可以完全移除不再需要的網站
  - When: 用戶決定不再使用某個網站時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該網站
  - 網站必須存在
- 前置（參數）:
  - websiteId 必填
- 後置（狀態）:
  - 網站被移除，狀態變為 DELETED
  - 所有託管資源被清除
  - 若有進行中的部署，應被取消
  - 觸發 WebsitePermanentlyDeleted 事件

## Read Models

### ListWebsites
- **Actor**: User
- **Aggregates**: Website
- **回傳欄位**: name, status（網站清單）
- **Description**:
  - What: 查詢用戶擁有的所有網站清單
  - Why: 讓用戶可以總覽自己的所有網站及其狀態
  - When: 用戶進入網站管理頁面時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
- 前置（參數）:
  - 無
- 後置（回應）:
  - 回傳用戶所有網站的清單（含 name, status）
  - 若無網站，回傳空清單

### GetWebsite
- **Actor**: User
- **Aggregates**: Website
- **回傳欄位**: id, name, subdomain, status, currentStep, progressPercentage, createdAt, deploymentStartedAt, deploymentCompletedAt, wordpressUrl, wpAdminUrl, wpAdminUser, wpAdminPassword, linkedDomain, errorMessage
- **Description**:
  - What: 查詢單一網站的完整詳細資訊
  - Why: 讓用戶可以查看網站的配置、狀態和憑證
  - When: 用戶點擊某個網站查看詳情時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該網站
  - 網站必須存在
- 前置（參數）:
  - websiteId 必填
- 後置（回應）:
  - 根據網站狀態回傳對應欄位
  - PROVISIONING: id, name, subdomain, status, currentStep, progressPercentage, createdAt
  - DEPLOYING: 同上 + deploymentStartedAt
  - ACTIVE: 同上 + wordpressUrl, wpAdminUrl, wpAdminUser, wpAdminPassword, deploymentCompletedAt, linkedDomain
  - FAILED: id, name, status, currentStep, errorMessage

### GetWebsiteLogs
- **Actor**: User
- **Aggregates**: Website
- **回傳欄位**: logs, total, limit, offset
- **Description**:
  - What: 查詢網站的部署/運行日誌
  - Why: 讓用戶可以排查問題和監控部署/運行狀態
  - When: 用戶需要查看網站日誌時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該網站
- 前置（參數）:
  - websiteId 必填
  - type 選填（deployment / runtime）
  - limit 選填（分頁用）
  - offset 選填（分頁用）
- 後置（回應）:
  - 回傳日誌清單（依時間排序）
  - 支援依 type 篩選（deployment / runtime）
  - 支援分頁（limit, offset, total）
  - 部署日誌包含：step, status, message, timestamp
  - 運行日誌包含：來自 pods 的運行時日誌

## Downstream Flows

| 觸發事件 | 流程 | 說明 |
|----------|------|------|
| WebsiteCreated | [部署網站（系統自動流程）](websites-system/es.md) | 系統自動配置基礎設施並部署 WordPress |
