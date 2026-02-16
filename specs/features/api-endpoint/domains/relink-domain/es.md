# Event Storming: 移轉網域至其他網站（系統非同步流程 — 子系統）

- **觸發來源**: [RelinkDomainToWebsite](../es.md) → 用戶將已綁定網域移轉至另一個網站後，系統非同步執行原子性移轉
- **基礎設施方案**: Nginx 反向代理路由重新配置 + WordPress 網址更新（舊網站還原 + 新網站設定）

## Actors

- **System** [系統]: 非同步執行移轉流程的系統內部角色，由父層 RelinkDomainToWebsite 觸發

## Aggregates

### Domain
> 被移轉的網域實體（定義於[父層 ES](../es.md)），移轉過程中 websiteId 和 linkedAt 會被更新

| 屬性 | 型別 | 說明 |
|------|------|------|
| status | DomainStatus | 保持 LINKED（目標不變） |
| websiteId | String | 舊網站 ID → 新網站 ID |
| linkedAt | Timestamp | 更新為移轉時間 |

### Website — 舊網站（既有 Aggregate）
> 原綁定的網站實體，移轉過程中 linkedDomain 與 URL 會被還原

| 屬性 | 型別 | 說明 |
|------|------|------|
| linkedDomain | String | 清除為 null |
| wordpressUrl | String | 還原為子網域 URL |
| wpAdminUrl | String | 還原為子網域管理後台 URL |

### Website — 新網站（既有 Aggregate）
> 移轉目標的網站實體，移轉過程中 linkedDomain 與 URL 會被更新

| 屬性 | 型別 | 說明 |
|------|------|------|
| linkedDomain | String | 設為網域名稱 |
| wordpressUrl | String | 更新為自訂網域 URL |
| wpAdminUrl | String | 更新為自訂網域管理後台 URL |

## External Ports

| Port | 說明 |
|------|------|
| Nginx Port | (1) 移除舊網站的 server block 設定；(2) 建立新網站的 server block 設定，將 `{domain}` 和 `www.{domain}` 轉發至新網站的 WordPress 容器 port；(3) 重新載入 Nginx 使變更生效 |
| WordPress Port | (1) 還原舊網站的 siteurl/home 為子網域 URL 並執行 search-replace；(2) 更新新網站的 siteurl/home 為自訂網域 URL 並執行 search-replace |

## Commands

### RemoveOldWebsiteRoutes
- **Actor**: System
- **Aggregate**: Website（舊網站）
- **Predecessors**: 無（本子系統的第一步）
- **參數**: domainId, oldWebsiteId
- **Description**:
  - What: 從 Nginx 反向代理中移除舊網站的自訂網域 server block 設定檔
  - Why: 移轉的第一步是斷開舊網站的路由，確保流量不再導向舊網站
  - When: 父層 RelinkDomainToWebsite 驗證通過後，作為非同步流程的第一步

#### Rules
- 前置（狀態）:
  - Nginx 反向代理容器必須處於運行中且可連線
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - oldWebsiteId 必須為有效的網站 ID
- 後置（成功）:
  - Nginx 設定目錄中的 `{domain}.conf` 已刪除
  - Nginx 已重新載入
- 後置（失敗）:
  - Nginx 容器未運行 → 拋出錯誤，errorMessage: `Nginx reverse proxy is not running`
  - Nginx reload 失敗 → 拋出錯誤，errorMessage: `Nginx reload failed: {nginx_error}`

### RestoreOldWordPressSiteUrl
- **Actor**: System
- **Aggregate**: Website（舊網站）
- **Predecessors**: RemoveOldWebsiteRoutes
- **參數**: domainId, oldWebsiteId
- **Description**:
  - What: 透過 WordPress Port 還原舊網站的 WordPress 設定，將 siteurl/home 恢復為子網域 URL，並 search-replace 資料庫中的自訂網域 URL
  - Why: 舊網站不再使用自訂網域，必須還原 URL 以確保子網域存取正常
  - When: RemoveOldWebsiteRoutes 完成後自動執行

#### Rules
- 前置（狀態）:
  - RemoveOldWebsiteRoutes 步驟必須已完成
  - 舊網站的 WordPress 實例必須處於運行中
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - oldWebsiteId 必須為有效的網站 ID
- 後置（成功）:
  - 舊網站的 WordPress siteurl/home 還原為 `https://{oldSubdomain}.{BASE_DOMAIN}`
  - 舊網站資料庫中所有自訂網域 URL 已替換回子網域 URL
  - 舊網站的 wordpressUrl 還原
  - 舊網站的 wpAdminUrl 還原
- 後置（失敗）:
  - WordPress 不可連線 → 拋出錯誤，errorMessage: `WordPress is not reachable for website: {oldWebsiteId}`

### AddNewWebsiteRoutes
- **Actor**: System
- **Aggregate**: Website（新網站）
- **Predecessors**: RestoreOldWordPressSiteUrl
- **參數**: domainId, newWebsiteId
- **Description**:
  - What: 在 Nginx 反向代理中建立新網站的 server block 設定，將 `{domain}` 和 `www.{domain}` 轉發至新網站的 WordPress 容器 port
  - Why: 路由必須指向新網站，自訂網域才能存取新網站的內容
  - When: RestoreOldWordPressSiteUrl 完成後自動執行

#### Rules
- 前置（狀態）:
  - RestoreOldWordPressSiteUrl 步驟必須已完成
  - Nginx 反向代理容器必須處於運行中
  - 新網站必須已有 containerPort
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - newWebsiteId 必須為有效的網站 ID
- 後置（成功）:
  - Nginx 設定目錄中新增 `{domain}.conf`，proxy_pass 至新網站的 `http://localhost:{containerPort}`
  - Nginx 已重新載入
- 後置（失敗）:
  - Nginx 容器未運行 → 拋出錯誤，errorMessage: `Nginx reverse proxy is not running`
  - 新網站缺少 containerPort → 拋出錯誤，errorMessage: `containerPort is not set for website: {newWebsiteId}`

### UpdateNewWordPressSiteUrl
- **Actor**: System
- **Aggregate**: Website（新網站）
- **Predecessors**: AddNewWebsiteRoutes
- **參數**: domainId, newWebsiteId
- **Description**:
  - What: 透過 WordPress Port 更新新網站的 WordPress 設定，將 siteurl/home 設為自訂網域 URL，並 search-replace 資料庫中的子網域 URL
  - Why: 新網站的 WordPress 內部 URL 必須與自訂網域一致
  - When: AddNewWebsiteRoutes 完成後自動執行

#### Rules
- 前置（狀態）:
  - AddNewWebsiteRoutes 步驟必須已完成
  - 新網站的 WordPress 實例必須處於運行中
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - newWebsiteId 必須為有效的網站 ID
- 後置（成功）:
  - 新網站的 WordPress siteurl/home 更新為 `https://{domain}`
  - 新網站資料庫中所有子網域 URL 已替換為自訂網域 URL
  - 新網站的 wordpressUrl 更新為 `https://{domain}`
  - 新網站的 wpAdminUrl 更新為 `https://{domain}/wp-admin`
- 後置（失敗）:
  - WordPress 不可連線 → 拋出錯誤，errorMessage: `WordPress is not reachable for website: {newWebsiteId}`

### TransferDomainBinding
- **Actor**: System
- **Aggregate**: Domain, Website（舊）, Website（新）
- **Predecessors**: UpdateNewWordPressSiteUrl
- **參數**: domainId, oldWebsiteId, newWebsiteId
- **Description**:
  - What: 原子性地更新 Domain 的 websiteId 指向新網站、更新 linkedAt、清除舊網站的 linkedDomain、設定新網站的 linkedDomain
  - Why: 確保 Domain 與兩個 Website 的綁定關係在資料庫層面一致更新
  - When: UpdateNewWordPressSiteUrl 完成後，作為移轉流程的最後一步

#### Rules
- 前置（狀態）:
  - UpdateNewWordPressSiteUrl 步驟必須已完成
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - oldWebsiteId 必須為有效的網站 ID
  - newWebsiteId 必須為有效的網站 ID
- 後置（成功）:
  - Domain 的 websiteId 更新為 newWebsiteId
  - Domain 的 linkedAt 更新為當前時間
  - Domain status 保持 LINKED
  - 舊 Website 的 linkedDomain 清除為 null
  - 新 Website 的 linkedDomain 設為網域名稱

### HandleRelinkFailure
- **Actor**: System
- **Aggregate**: Domain, Website（舊）, Website（新）
- **Predecessors**: 無（可在任何步驟失敗時觸發）
- **參數**: domainId, failedStep, errorMessage
- **Description**:
  - What: 當任何移轉步驟執行失敗時，系統嘗試回滾已完成的步驟，恢復 Domain 與舊網站的綁定關係
  - Why: 移轉是原子性操作，部分完成的狀態不可接受，必須回滾至移轉前的狀態
  - When: 任何移轉步驟執行失敗時

#### Rules
- 前置（狀態）:
  - 移轉流程正在進行中
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - failedStep 必須為有效的步驟名稱
  - errorMessage 必須非空
- 後置（狀態）:
  - 若 RemoveOldWebsiteRoutes 已完成 → 重新建立舊網站的 Nginx 路由
  - 若 RestoreOldWordPressSiteUrl 已完成 → 重新更新舊網站 WordPress URL 為自訂網域
  - Domain 保持 LINKED 狀態，websiteId 指向舊網站
  - Domain 寫入 error（錯誤訊息）

## Read Models

(無 — 移轉進度透過父層 [GetRelinkProgress](../es.md) SSE 串流推送)

## 後置條件驗證對應

**本子系統的後置條件透過父層 API 驗證。**

| 後置條件 | 驗證方式（父層 API） |
|----------|---------------------|
| Domain websiteId → 新網站 | [GetDomain](../es.md) → websiteId 欄位 |
| Domain status 保持 LINKED | [GetDomain](../es.md) → status 欄位 |
| 舊 Website linkedDomain 清除 | [GetWebsite](../../websites/es.md) → linkedDomain 為空 |
| 新 Website linkedDomain 設定 | [GetWebsite](../../websites/es.md) → linkedDomain 欄位 |
| 新 Website WordPress URL 更新 | 透過自訂網域存取新網站內容 |
| 舊 Website WordPress URL 還原 | 透過子網域存取舊網站內容 |
| 移轉進度推送 | [GetRelinkProgress](../es.md) → SSE 串流 |
