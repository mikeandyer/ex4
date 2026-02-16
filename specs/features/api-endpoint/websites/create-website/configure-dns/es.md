# Event Storming: 設定 DNS（系統自動流程 — 子系統）

- **觸發來源**: [ConfigureDNS](../es.md) → 父層部署流程的最後一步
- **基礎設施方案**: Cloudflare DNS + Cloudflare Tunnel + 本機 Nginx 反向代理（MacBook），透過 Cloudflare API 建立 DNS 記錄，由 Cloudflare Tunnel 將流量安全導入本機，再由 Nginx 反向代理路由至對應的 WordPress 容器 port

## 系統層級配置（環境變數）

> 以下為系統層級的基礎設施配置，所有網站共用，不屬於 Website 實體屬性。

| 環境變數 | 說明 |
|----------|------|
| `CLOUDFLARE_API_TOKEN` | Cloudflare API 認證 Token |
| `CLOUDFLARE_ZONE_ID` | Cloudflare DNS Zone ID（對應 baseDomain 的 zone） |
| `BASE_DOMAIN` | 系統基礎網域（如 `mywebsitebuilder.com`），所有網站的子網域皆掛載於此 |
| `CLOUDFLARE_TUNNEL_ID` | Cloudflare Tunnel ID，已預先建立並運行，將 `*.{BASE_DOMAIN}` 流量導入本機 |

## Actors

- **System** [系統]: 自動化 DNS 設定流程的執行者，由父層 ConfigureDNS 觸發

## Aggregates

### Website
> 被部署的網站實體（定義於[父層 ES](../es.md)），DNS 設定過程中新增以下屬性

| 屬性 | 型別 | 說明 |
|------|------|------|
| dnsRecordId | String | Cloudflare DNS 記錄 ID（用於後續更新或刪除 DNS 記錄） |
| proxyConfigPath | String | 此網站在 Nginx 反向代理中的設定檔路徑（如 `/etc/nginx/conf.d/{subdomain}.conf`） |

## External Ports

| Port | 說明 |
|------|------|
| Cloudflare DNS API | 透過 Cloudflare API 建立、查詢、刪除 DNS 記錄（CNAME），將 `{subdomain}.{BASE_DOMAIN}` 指向 Cloudflare Tunnel |
| Cloudflare Tunnel (`cloudflared`) | 預先建立並運行的安全通道，將 Cloudflare 邊緣網路的流量導入本機 Nginx（port 80），不需公網 IP |
| 共享 Nginx 反向代理 | 所有 WordPress 網站共用的 Nginx 容器，監聽 port 80（接收來自 Cloudflare Tunnel 的流量），根據 Host header 將請求轉發至對應的 WordPress 容器 port。設定檔透過 Docker volume mount 掛載至 `/etc/nginx/conf.d/` |

## Commands

### CreateDNSRecord
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: 無（本子系統的第一步）
- **參數**: websiteId
- **Description**:
  - What: 透過 Cloudflare API 建立一筆 CNAME DNS 記錄，將 `{subdomain}.{BASE_DOMAIN}` 指向已建立的 Cloudflare Tunnel（`{CLOUDFLARE_TUNNEL_ID}.cfargotunnel.com`），使外部請求經由 Cloudflare 邊緣網路透過 Tunnel 到達本機
  - Why: DNS 記錄是子網域可被瀏覽器解析的前提，必須先在 DNS 層建立記錄將流量導向 Cloudflare Tunnel，後續的反向代理路由才有意義
  - When: 父層 ConfigureDNS 被觸發後，作為第一個子步驟自動執行

#### Rules
- 前置（狀態）:
  - Cloudflare API 必須可連線且認證有效（`CLOUDFLARE_API_TOKEN`）
  - Cloudflare Tunnel 必須處於運行中（`cloudflared` 容器健康）
  - Website 的 subdomain 不可為空
  - 該 subdomain 在 Cloudflare DNS zone（`CLOUDFLARE_ZONE_ID`）中尚未存在同名記錄（避免衝突）
- 前置（參數）:
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - Cloudflare DNS zone 中新增一筆 CNAME 記錄（`{subdomain}.{BASE_DOMAIN}` → `{CLOUDFLARE_TUNNEL_ID}.cfargotunnel.com`），模式為 Proxied（橘雲，流量經 Cloudflare 邊緣網路）
  - Website 寫入 dnsRecordId（Cloudflare API 回傳的記錄 ID）
- 後置（失敗）:
  - Cloudflare API 認證失敗（Token 無效或過期）→ 拋出錯誤，errorMessage: `Cloudflare API authentication failed`
  - Cloudflare Tunnel 未運行 → 拋出錯誤，errorMessage: `Cloudflare Tunnel is not running`
  - subdomain 已存在於 DNS zone 中 → 拋出錯誤，errorMessage: `DNS record already exists for subdomain: {subdomain}`
  - Cloudflare API 回傳非預期錯誤（如 rate limit、zone not found）→ 拋出錯誤，errorMessage: `Cloudflare API error: {api_error_message}`

### RegisterSubdomainRoute
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: CreateDNSRecord
- **參數**: websiteId
- **Description**:
  - What: 在共享 Nginx 反向代理容器的 volume mount 目錄中建立一筆 server block 設定檔，將 `{subdomain}.{BASE_DOMAIN}` 的 HTTP 請求轉發至該網站的 WordPress 容器（`localhost:{containerPort}`），重新載入 Nginx 使設定生效，並根據 subdomain 與 `BASE_DOMAIN` 生成 wordpressUrl 與 wpAdminUrl
  - Why: Cloudflare Tunnel 將流量導入本機 Nginx 後，Nginx 需根據 Host header 路由至正確的 WordPress 容器，並產出用戶最終使用的存取網址
  - When: CreateDNSRecord 完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - CreateDNSRecord 步驟必須已完成（DNS 記錄已建立）
  - 共享 Nginx 反向代理容器必須處於運行中且可連線
  - Website 必須已有 containerPort（由 InstallWordPress 子系統的 DeployWordPressContainer 設定）
  - 該 subdomain 尚未存在於 Nginx 設定中（避免重複建立路由）
- 前置（參數）:
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - Nginx volume mount 目錄中新增一筆設定檔（`{subdomain}.conf`），內含 server block 將 `{subdomain}.{BASE_DOMAIN}` proxy_pass 至 `http://localhost:{containerPort}`
  - Nginx 已重新載入（reload），新路由規則生效
  - Website 寫入 proxyConfigPath（設定檔路徑）
  - Website 寫入 wordpressUrl（格式：`https://{subdomain}.{BASE_DOMAIN}`，因 Cloudflare Proxied 模式自動提供 HTTPS）
  - Website 寫入 wpAdminUrl（格式：`https://{subdomain}.{BASE_DOMAIN}/wp-admin`）
- 後置（失敗）:
  - Nginx 容器未運行或不可連線 → 拋出錯誤，errorMessage: `Nginx reverse proxy is not running`
  - Website 缺少 containerPort → 拋出錯誤，errorMessage: `containerPort is not set for website: {websiteId}`
  - subdomain 已存在於 Nginx 設定中 → 拋出錯誤，errorMessage: `Nginx config already exists for subdomain: {subdomain}`
  - Nginx reload 失敗（設定檔語法錯誤）→ 拋出錯誤，errorMessage: `Nginx reload failed: {nginx_error}`

### VerifyDNSAccess
- **Actor**: System
- **Aggregate**: Website
- **Predecessors**: RegisterSubdomainRoute
- **參數**: websiteId
- **Description**:
  - What: 透過生成的 wordpressUrl 發送 HTTP 請求，驗證完整的 DNS 解析 → Cloudflare Tunnel → Nginx 反向代理 → WordPress 容器鏈路是否正確運作，並檢查回應內容包含 WordPress 特徵標記
  - Why: 確保整條鏈路（Cloudflare DNS → Tunnel → Nginx → WordPress）皆已正確設定，網站內容可正常存取，才能將網站標記為部署完成（ACTIVE）
  - When: RegisterSubdomainRoute 完成後，系統自動執行

#### Rules
- 前置（狀態）:
  - RegisterSubdomainRoute 步驟必須已完成
  - Website 必須已有 wordpressUrl
- 前置（參數）:
  - websiteId 必須為有效的網站 ID
- 後置（成功）:
  - HTTP 健康檢查通過：透過 wordpressUrl 發送 GET 請求，確認回應為 HTTP 200 且回應內容包含 WordPress 特徵標記（如 `wp-content` 或 `<meta name="generator" content="WordPress">`）
  - 若首次檢查未通過（DNS 傳播延遲），最多重試 3 次，每次間隔 5 秒
  - 父層 ConfigureDNS 統一處理 currentStep、progressPercentage、status 的更新
- 後置（失敗）:
  - 重試 3 次後仍無法連線（DNS 未解析或 Tunnel 斷線）→ 拋出錯誤，errorMessage: `DNS access verification failed: unable to reach {wordpressUrl} after 3 retries`
  - HTTP 回應非 200（如 502 Bad Gateway，表示 Nginx → WordPress 容器路由失敗）→ 拋出錯誤，errorMessage: `DNS access verification failed: HTTP {status_code} from {wordpressUrl}`
  - HTTP 200 但回應內容不包含 WordPress 特徵標記（路由到錯誤的服務）→ 拋出錯誤，errorMessage: `DNS access verification failed: WordPress content not detected at {wordpressUrl}`

## Read Models

(無)
