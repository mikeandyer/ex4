# Event Storming: 綁定網域至網站（系統非同步流程 — 子系統）

- **觸發來源**: [LinkDomainToWebsite](../es.md) → 用戶將已驗證網域綁定至網站後，系統非同步執行基礎設施配置
- **基礎設施方案**: Nginx 反向代理路由配置 + WordPress 網址更新（wp-cli search-replace）

## Actors

- **System** [系統]: 非同步執行綁定流程的系統內部角色，由父層 LinkDomainToWebsite 觸發

## Aggregates

### Domain
> 被綁定的網域實體（定義於[父層 ES](../es.md)），綁定過程中狀態與屬性會被更新

| 屬性 | 型別 | 說明 |
|------|------|------|
| status | DomainStatus | VERIFIED → LINKED |
| websiteId | String | 綁定的網站 ID |
| linkedAt | Timestamp | 綁定時間 |

### Website（既有 Aggregate）
> 目標網站實體，綁定過程中 linkedDomain 會被更新

| 屬性 | 型別 | 說明 |
|------|------|------|
| linkedDomain | String | 綁定的自訂網域名稱 |
| wordpressUrl | String | WordPress 網站 URL（綁定後更新為自訂網域） |
| wpAdminUrl | String | WordPress 管理後台 URL |

## External Ports

| Port | 說明 |
|------|------|
| Nginx Port | 在共享 Nginx 反向代理中新增 server block，將 `{domain}` 和 `www.{domain}` 的 HTTP 請求轉發至對應的 WordPress 容器（`localhost:{containerPort}`），並重新載入 Nginx 使設定生效 |
| WordPress Port | 透過 wp-cli 更新 WordPress 的 siteurl 與 home 設定為自訂網域 URL，並執行 search-replace 將資料庫中所有舊子網域 URL 替換為新的自訂網域 URL |

## Commands

### AddReverseProxyRoutes
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: 無（本子系統的第一步）
- **參數**: domainId, websiteId
- **Description**:
  - What: 在 Nginx 反向代理中建立兩筆 server block 設定：(1) root domain（如 `example.com`）和 (2) www 子網域（如 `www.example.com`），將請求轉發至目標網站的 WordPress 容器 port
  - Why: 反向代理路由是自訂網域可存取的前提，必須先建立路由，WordPress 的網址更新才有意義
  - When: 父層 LinkDomainToWebsite 驗證通過後，作為非同步流程的第一步執行

#### Rules
- 前置（狀態）:
  - Nginx 反向代理容器必須處於運行中且可連線
  - Website 必須已有 containerPort
  - 該 domain 尚未存在於 Nginx 設定中
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - Nginx 設定目錄中新增 `{domain}.conf`，含兩個 server block（root domain + www），proxy_pass 至 `http://localhost:{containerPort}`
  - Nginx 已重新載入（reload），路由規則生效
- 後置（失敗）:
  - Nginx 容器未運行 → 拋出錯誤，errorMessage: `Nginx reverse proxy is not running`
  - Website 缺少 containerPort → 拋出錯誤，errorMessage: `containerPort is not set for website: {websiteId}`
  - domain 已存在於 Nginx 設定中 → 拋出錯誤，errorMessage: `Nginx config already exists for domain: {domain}`
  - Nginx reload 失敗 → 拋出錯誤，errorMessage: `Nginx reload failed: {nginx_error}`

### UpdateWordPressSiteUrl
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: AddReverseProxyRoutes
- **參數**: domainId, websiteId
- **Description**:
  - What: 透過 WordPress Port 更新目標網站的 WordPress 設定：(1) 將 siteurl 與 home 更新為 `https://{domain}`；(2) 執行 search-replace 將資料庫中所有 `https://{subdomain}.{BASE_DOMAIN}` 替換為 `https://{domain}`
  - Why: WordPress 內部的 URL 設定必須與實際存取網址一致，否則會發生重導向迴圈或資源載入失敗
  - When: AddReverseProxyRoutes 完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - AddReverseProxyRoutes 步驟必須已完成
  - WordPress 實例必須處於運行中狀態
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - WordPress siteurl 更新為 `https://{domain}`
  - WordPress home 更新為 `https://{domain}`
  - 資料庫中所有舊子網域 URL 已替換為新的自訂網域 URL
  - Website 寫入更新後的 wordpressUrl（`https://{domain}`）
  - Website 寫入更新後的 wpAdminUrl（`https://{domain}/wp-admin`）
- 後置（失敗）:
  - WordPress 不可連線 → 拋出錯誤，errorMessage: `WordPress is not reachable for website: {websiteId}`
  - search-replace 失敗 → 拋出錯誤，errorMessage: `WordPress URL update failed: {error}`

### FinalizeDomainLink
- **Actor**: System
- **Aggregate**: Domain, Website
- **Predecessors**: UpdateWordPressSiteUrl
- **參數**: domainId, websiteId
- **Description**:
  - What: 更新 Domain 與 Website 的綁定狀態：Domain 的 status 設為 LINKED、寫入 websiteId 和 linkedAt；Website 的 linkedDomain 設為網域名稱
  - Why: 確保系統狀態正確反映綁定關係，前端可根據狀態顯示綁定結果
  - When: UpdateWordPressSiteUrl 完成後，作為綁定流程的最後一步

#### Rules
- 前置（狀態）:
  - UpdateWordPressSiteUrl 步驟必須已完成
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - Domain status 更新為 LINKED
  - Domain 寫入 websiteId
  - Domain 寫入 linkedAt
  - Website 寫入 linkedDomain（網域名稱）

### HandleLinkFailure
- **Actor**: System
- **Aggregate**: Domain
- **Predecessors**: 無（可在任何步驟失敗時觸發）
- **參數**: domainId, failedStep, errorMessage
- **Description**:
  - What: 當任何綁定步驟執行失敗時，系統記錄錯誤並將 Domain 標記為失敗
  - Why: 確保綁定失敗時系統狀態正確反映，用戶可看到錯誤訊息
  - When: AddReverseProxyRoutes 或 UpdateWordPressSiteUrl 執行失敗時

#### Rules
- 前置（狀態）:
  - Domain status 為 VERIFIED（綁定進行中但未完成）
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - failedStep 必須為有效的步驟名稱
  - errorMessage 必須非空
- 後置（狀態）:
  - Domain status 更新為 FAILED
  - Domain 寫入 error（錯誤訊息）

## Read Models

(無 — 綁定進度透過父層 [GetLinkProgress](../es.md) SSE 串流推送)

## 後置條件驗證對應

**本子系統的後置條件透過父層 API 驗證。**

| 後置條件 | 驗證方式（父層 API） |
|----------|---------------------|
| Domain status → LINKED | [GetDomain](../es.md) → status 欄位 |
| Domain websiteId 寫入 | [GetDomain](../es.md) → websiteId 欄位 |
| Website linkedDomain 寫入 | [GetWebsite](../../websites/es.md) → linkedDomain 欄位 |
| WordPress URL 更新 | 透過自訂網域存取網站內容 |
| 綁定進度推送 | [GetLinkProgress](../es.md) → SSE 串流 |
