# Event Storming: 網域核心服務（系統內部流程 — 子系統）

- **觸發來源**: [RegisterDomain, VerifyDNS, DeleteDomain](../es.md) → 父層用戶操作中需要外部系統交互的步驟
- **基礎設施方案**: DNS 查詢（公開 DNS 解析器）+ Cloudflare API（自訂主機名稱管理）

## 系統層級配置（環境變數）

> 以下為系統層級的基礎設施配置，所有網域操作共用。

| 環境變數 | 說明 |
|----------|------|
| `CLOUDFLARE_API_TOKEN` | Cloudflare API 認證 Token |
| `CLOUDFLARE_ZONE_ID` | Cloudflare DNS Zone ID |
| `INGRESS_IP` | A 記錄指向的伺服器 IP（如 `198.51.100.1`） |
| `CNAME_TARGET` | CNAME 指向目標（如 `pointing.clouba.net`） |

## Actors

- **System** [系統]: 執行 DNS 查詢、Cloudflare API 操作的系統內部角色，由父層用戶 Command 觸發

## Aggregates

### Domain
> 用戶註冊的網域實體（定義於[父層 ES](../es.md)），核心服務過程中屬性會被更新

| 屬性 | 型別 | 說明 |
|------|------|------|
| cloudflareHostnameId | String | Cloudflare 自訂主機名稱 ID（VerifyDNS 時建立） |
| verifiedAt | Timestamp | DNS 驗證通過時間 |
| status | DomainStatus | 網域狀態（PENDING_DNS → VERIFIED） |

## External Ports

| Port | 說明 |
|------|------|
| DNS Port | 查詢 DNS 記錄：(1) 查詢 nameservers 以偵測 DNS 供應商；(2) 透過 10 個公開 DNS 解析器（Google 8.8.8.8, Cloudflare 1.1.1.1, OpenDNS 等）查詢 A 記錄與 CNAME 記錄的傳播率 |
| Cloudflare API | 管理 Cloudflare 自訂主機名稱：建立（VerifyDNS 時為 www 子網域啟用 SSL）與刪除（DeleteDomain 時清除） |

## Commands

### DetectDNSProvider
- **Actor**: System
- **Aggregate**: 無（資料來自外部 DNS 查詢，不更新 Aggregate）
- **Predecessors**: 無
- **參數**: domain
- **Description**:
  - What: 透過 DNS Port 查詢網域的 nameservers，比對已知 DNS 供應商資料庫（GoDaddy、Namecheap、Cloudflare、Route53、Google Domains 等），回傳供應商名稱與專屬設定指引
  - Why: 讓用戶知道去哪裡設定 DNS 記錄，降低設定門檻。RegisterDomain 在建立記錄後呼叫此步驟以回傳指引
  - When: 父層 RegisterDomain 或 DetectDNSProvider（Read Model）被觸發時

#### Rules
- 前置（狀態）:
  - DNS Port 必須可連線（網路正常）
- 前置（參數）:
  - domain 必須為有效的網域格式
- 後置（成功）:
  - 回傳供應商名稱（如 GoDaddy、Namecheap）
  - 回傳 nameservers 清單
  - 回傳供應商的 DNS 設定頁面 URL
  - 回傳逐步設定說明（A 記錄與 CNAME 記錄的設定步驟）
- 後置（失敗）:
  - DNS 查詢失敗（網路不可達）→ 回傳通用設定指引，provider 為 Unknown
  - 無法辨識供應商（nameservers 不在已知清單中）→ 回傳通用設定指引，provider 為 Unknown

### CheckDNSPropagation
- **Actor**: System
- **Aggregate**: Domain（讀取 ingressIp、cnameTarget，不更新）
- **Predecessors**: 無
- **參數**: domainId
- **Description**:
  - What: 透過 DNS Port 平行查詢 10 個公開 DNS 解析器，確認 A 記錄（root domain → ingressIp）與 CNAME 記錄（www → cnameTarget）的傳播率
  - Why: DNS 傳播需要時間（通常數分鐘到 48 小時），用戶需要知道何時可以進行驗證。此步驟提供即時傳播狀態
  - When: 父層 CheckDNSPropagation（Read Model）或 VerifyDNS 的前置檢查被觸發時

#### Rules
- 前置（狀態）:
  - Domain 必須存在且 status 為 PENDING_DNS
  - DNS Port 必須可連線
- 前置（參數）:
  - domainId 必須為有效的網域 ID
- 後置（成功）:
  - 回傳 A 記錄傳播率（0-100%）：10 個解析器中，root domain 正確指向 ingressIp 的比例
  - 回傳 CNAME 記錄傳播率（0-100%）：10 個解析器中，www 子網域正確指向 cnameTarget 的比例
  - 回傳 readyToVerify = A 記錄或 CNAME 記錄任一傳播率 ≥ 50%
- 後置（失敗）:
  - DNS 查詢超時 → 傳播率以已成功查詢的解析器為分母計算

### CreateCloudflareHostname
- **Actor**: System
- **Aggregate**: Domain
- **Predecessors**: CheckDNSPropagation（傳播率達標後）
- **參數**: domainId
- **Description**:
  - What: 透過 Cloudflare API 為網域的 www 子網域建立自訂主機名稱（Custom Hostname），啟用 SSL 證書
  - Why: Cloudflare 自訂主機名稱讓 www 子網域可以使用 HTTPS，這是安全存取的必要條件
  - When: 父層 VerifyDNS 確認 DNS 傳播達標後，作為驗證流程的一部分執行

#### Rules
- 前置（狀態）:
  - Domain status 必須為 PENDING_DNS
  - DNS 傳播率已達 50% 以上（A 記錄或 CNAME 任一）
  - 網域配額未超限
  - Cloudflare API 必須可連線且認證有效（`CLOUDFLARE_API_TOKEN`）
- 前置（參數）:
  - domainId 必須為有效的網域 ID
- 後置（成功）:
  - Cloudflare 建立自訂主機名稱（www.{domain}）
  - Domain 寫入 cloudflareHostnameId
  - Domain status 更新為 VERIFIED
  - Domain 寫入 verifiedAt
- 後置（失敗）:
  - Cloudflare API 認證失敗 → 拋出錯誤，errorMessage: `Cloudflare API authentication failed`
  - Cloudflare API 回傳非預期錯誤 → 拋出錯誤，errorMessage: `Cloudflare API error: {api_error_message}`

### DeleteCloudflareHostname
- **Actor**: System
- **Aggregate**: Domain
- **Predecessors**: 無
- **參數**: domainId
- **Description**:
  - What: 透過 Cloudflare API 刪除網域的自訂主機名稱，釋放 Cloudflare 資源
  - Why: 刪除網域時需清除對應的 Cloudflare 資源，避免殘留
  - When: 父層 DeleteDomain 被觸發時，若 Domain 有 cloudflareHostnameId

#### Rules
- 前置（狀態）:
  - Domain 必須有 cloudflareHostnameId（若無則跳過此步驟）
  - Cloudflare API 必須可連線且認證有效
- 前置（參數）:
  - domainId 必須為有效的網域 ID
- 後置（成功）:
  - Cloudflare 自訂主機名稱已刪除
  - Domain 的 cloudflareHostnameId 清除為 null
- 後置（失敗）:
  - Cloudflare API 錯誤 → 記錄警告日誌但不阻止刪除流程（軟刪除仍繼續）

## Read Models

(無)

## 後置條件驗證對應

**本子系統的後置條件透過父層 API 驗證。**

| 後置條件 | 驗證方式（父層 API） |
|----------|---------------------|
| DNS 供應商偵測結果 | [DetectDNSProvider](../es.md) → provider, nameservers, instructions |
| DNS 傳播率 | [CheckDNSPropagation](../es.md) → a_record_propagation, cname_propagation, ready_to_verify |
| Cloudflare 主機名稱建立 | [GetDomain](../es.md) → cloudflareHostnameId 非空 |
| Domain 狀態更新 | [GetDomain](../es.md) → status 欄位 |
| Cloudflare 主機名稱清除 | [GetDomain](../es.md) → cloudflareHostnameId 為空 |
