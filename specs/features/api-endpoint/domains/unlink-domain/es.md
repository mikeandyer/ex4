# Event Storming: 解綁網域（系統非同步流程 — 子系統）

- **觸發來源**: [UnlinkDomainFromWebsite](../es.md) → 用戶解綁網域後，系統非同步還原基礎設施配置
- **基礎設施方案**: Nginx 反向代理路由移除 + WordPress 網址還原（wp-cli search-replace）

## Actors

- **System** [系統]: 非同步執行解綁流程的系統內部角色，由父層 UnlinkDomainFromWebsite 觸發

## Aggregates

### Domain
> 被解綁的網域實體（定義於[父層 ES](../es.md)），解綁過程中狀態與屬性會被更新

| 屬性 | 型別 | 說明 |
|------|------|------|
| status | DomainStatus | LINKED → VERIFIED |
| websiteId | String | 清除為 null |
| linkedAt | Timestamp | 清除為 null |

### Website（既有 Aggregate）
> 原綁定的網站實體，解綁過程中 linkedDomain 與 URL 會被還原

| 屬性 | 型別 | 說明 |
|------|------|------|
| linkedDomain | String | 清除為 null |
| wordpressUrl | String | 還原為子網域 URL |
| wpAdminUrl | String | 還原為子網域管理後台 URL |

## External Ports

| Port | 說明 |
|------|------|
| Nginx Port | 從共享 Nginx 反向代理中移除 `{domain}` 和 `www.{domain}` 的 server block 設定，並重新載入 Nginx 使變更生效 |
| WordPress Port | 透過 wp-cli 還原 WordPress 的 siteurl 與 home 為原始子網域 URL，並執行 search-replace 將資料庫中所有自訂網域 URL 替換回子網域 URL |

## Commands

### RemoveReverseProxyRoutes
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: 無（本子系統的第一步）
- **參數**: domainId, websiteId
- **Description**:
  - What: 從 Nginx 反向代理中移除自訂網域的 server block 設定檔（`{domain}.conf`），並重新載入 Nginx 使路由失效
  - Why: 解綁後自訂網域不應再路由至該網站，移除 Nginx 設定確保流量不再被導向
  - When: 父層 UnlinkDomainFromWebsite 驗證通過後，作為非同步流程的第一步執行

#### Rules
- 前置（狀態）:
  - Nginx 反向代理容器必須處於運行中且可連線
  - 該 domain 的 Nginx 設定檔必須存在
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - Nginx 設定目錄中的 `{domain}.conf` 已刪除
  - Nginx 已重新載入（reload），路由規則已失效
- 後置（失敗）:
  - Nginx 容器未運行 → 拋出錯誤，errorMessage: `Nginx reverse proxy is not running`
  - 設定檔不存在 → 記錄警告日誌但繼續流程（冪等性）
  - Nginx reload 失敗 → 拋出錯誤，errorMessage: `Nginx reload failed: {nginx_error}`

### RestoreWordPressSiteUrl
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: RemoveReverseProxyRoutes
- **參數**: domainId, websiteId
- **Description**:
  - What: 透過 WordPress Port 還原目標網站的 WordPress 設定：(1) 將 siteurl 與 home 還原為 `https://{subdomain}.{BASE_DOMAIN}`；(2) 執行 search-replace 將資料庫中所有 `https://{domain}` 替換為 `https://{subdomain}.{BASE_DOMAIN}`
  - Why: 解綁後 WordPress 的內部 URL 必須恢復為子網域 URL，否則網站將無法正常存取
  - When: RemoveReverseProxyRoutes 完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - RemoveReverseProxyRoutes 步驟必須已完成
  - WordPress 實例必須處於運行中狀態
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - WordPress siteurl 還原為 `https://{subdomain}.{BASE_DOMAIN}`
  - WordPress home 還原為 `https://{subdomain}.{BASE_DOMAIN}`
  - 資料庫中所有自訂網域 URL 已替換回子網域 URL
  - Website 寫入還原後的 wordpressUrl（`https://{subdomain}.{BASE_DOMAIN}`）
  - Website 寫入還原後的 wpAdminUrl（`https://{subdomain}.{BASE_DOMAIN}/wp-admin`）
- 後置（失敗）:
  - WordPress 不可連線 → 拋出錯誤，errorMessage: `WordPress is not reachable for website: {websiteId}`
  - search-replace 失敗 → 拋出錯誤，errorMessage: `WordPress URL restore failed: {error}`

### FinalizeDomainUnlink
- **Actor**: System
- **Aggregate**: Domain, Website
- **Predecessors**: RestoreWordPressSiteUrl
- **參數**: domainId, websiteId
- **Description**:
  - What: 更新 Domain 與 Website 的解綁狀態：Domain 的 status 恢復為 VERIFIED、清除 websiteId 和 linkedAt；Website 的 linkedDomain 清除為 null
  - Why: 確保系統狀態正確反映解綁結果，Domain 回到可再次綁定的狀態
  - When: RestoreWordPressSiteUrl 完成後，作為解綁流程的最後一步

#### Rules
- 前置（狀態）:
  - RestoreWordPressSiteUrl 步驟必須已完成
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - Domain status 更新為 VERIFIED
  - Domain 的 websiteId 清除為 null
  - Domain 的 linkedAt 清除為 null
  - Website 的 linkedDomain 清除為 null

### HandleUnlinkFailure
- **Actor**: System
- **Aggregate**: Domain
- **Predecessors**: 無（可在任何步驟失敗時觸發）
- **參數**: domainId, failedStep, errorMessage
- **Description**:
  - What: 當任何解綁步驟執行失敗時，系統記錄錯誤。Domain 保持 LINKED 狀態（回滾）
  - Why: 解綁失敗時不應改變 Domain 狀態，保持一致性，用戶可重試
  - When: RemoveReverseProxyRoutes 或 RestoreWordPressSiteUrl 執行失敗時

#### Rules
- 前置（狀態）:
  - Domain status 為 LINKED
- 前置（參數）:
  - domainId 必須為有效的網域 ID
  - failedStep 必須為有效的步驟名稱
  - errorMessage 必須非空
- 後置（狀態）:
  - Domain 寫入 error（錯誤訊息）
  - Domain status 保持 LINKED（不變更）

## Read Models

(無 — 解綁進度透過父層 [GetUnlinkProgress](../es.md) SSE 串流推送)

## 後置條件驗證對應

**本子系統的後置條件透過父層 API 驗證。**

| 後置條件 | 驗證方式（父層 API） |
|----------|---------------------|
| Domain status → VERIFIED | [GetDomain](../es.md) → status 欄位 |
| Domain websiteId 清除 | [GetDomain](../es.md) → websiteId 為 null |
| Website linkedDomain 清除 | [GetWebsite](../../websites/es.md) → linkedDomain 為空 |
| WordPress URL 還原 | 透過子網域存取網站內容 |
| 解綁進度推送 | [GetUnlinkProgress](../es.md) → SSE 串流 |
