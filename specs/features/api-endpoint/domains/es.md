# Event Storming: Standalone Domains

## Actors

- **User** [人]: 管理自訂網域的用戶，透過前端註冊網域、設定 DNS、綁定至網站

## Aggregates

### Domain
> 用戶註冊的獨立網域實體，可綁定至網站以提供自訂網址

| 屬性 | 型別 | 說明 |
|------|------|------|
| id | String | 網域唯一識別碼 |
| userId | String | 所屬用戶 ID |
| domain | String | 網域名稱（如 example.com），唯一 |
| status | DomainStatus | 網域狀態（PENDING_DNS → VERIFIED → LINKED / FAILED） |
| verifiedAt | Timestamp | DNS 驗證通過時間 |
| error | String | 錯誤訊息 |
| cloudflareHostnameId | String | Cloudflare 自訂主機名稱 ID（用於 www 子網域的 SSL） |
| websiteId | String | 綁定的網站 ID（LINKED 狀態時） |
| linkedAt | Timestamp | 綁定網站的時間 |
| cnameTarget | String | CNAME 指向目標（如 pointing.clouba.net） |
| ingressIp | String | A 記錄指向的 IP 位址 |
| createdAt | Timestamp | 建立時間 |
| updatedAt | Timestamp | 更新時間 |
| deletedAt | Timestamp | 軟刪除時間 |

### Website（既有 Aggregate 擴充）
> 擴充網站的網域綁定相關屬性

| 屬性 | 型別 | 說明 |
|------|------|------|
| linkedDomain | String | 綁定的自訂網域（由 Domain 系統寫入，每個網站最多綁定一個網域） |

### User（既有 Aggregate，配額計算參照）
> Domain 配額計算需參照 User 的付費狀態

| 屬性 | 型別 | 說明 |
|------|------|------|
| plan | UserPlan | 用戶方案（FREE / PAID） |

## Commands

### RegisterDomain
- **Actor**: User
- **Aggregate**: Domain
- **Predecessors**: 無
- **參數**: domain
- **Description**:
  - What: 用戶註冊一個自訂網域，系統偵測 DNS 供應商並回傳 DNS 設定指引（A 記錄與 CNAME 記錄）
  - Why: 讓用戶開始自訂網域的設定流程，系統需先記錄網域並提供正確的 DNS 設定方式
  - When: 用戶想要為網站使用自訂網域，在前端輸入網域名稱後

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
- 前置（參數）:
  - domain 必填
  - domain 格式須為有效的網域名稱（如 example.com）
  - 同一 domain 不可被其他用戶註冊（唯一約束）
  - 若同一 domain 已被該用戶軟刪除，可重新註冊（覆蓋軟刪除記錄）
- 後置（狀態）:
  - 建立 Domain 記錄，status 為 PENDING_DNS
  - 系統透過 nameserver 查詢偵測 DNS 供應商（如 GoDaddy、Namecheap、Cloudflare 等）
  - 回傳 DNS 設定指引：A 記錄（root domain → ingressIp）與 CNAME 記錄（www → cnameTarget）
  - 回傳偵測到的 DNS 供應商資訊（供應商名稱、DNS 設定頁面 URL、設定步驟說明）

### VerifyDNS
- **Actor**: User
- **Aggregate**: Domain
- **Predecessors**: RegisterDomain
- **參數**: domainId
- **Description**:
  - What: 用戶觸發 DNS 驗證，系統確認 DNS 傳播已達標（50% 以上），並建立 Cloudflare 自訂主機名稱以啟用 SSL
  - Why: DNS 驗證是網域可用的前提，必須確認 DNS 記錄正確指向後，才建立 Cloudflare 主機名稱（避免濫用 Cloudflare API 配額）
  - When: 用戶完成 DNS 設定後，在前端點擊「驗證 DNS」

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
  - Domain status 必須為 PENDING_DNS
  - DNS 傳播率必須達 50% 以上（A 記錄或 CNAME 記錄任一達標即可）
  - 網域配額未超限：已驗證網域數 < 配額上限（2 + 付費網站數 × 2）
- 前置（參數）:
  - domainId 必填
- 後置（狀態）:
  - 建立 Cloudflare 自訂主機名稱（針對 www 子網域）
  - Domain 寫入 cloudflareHostnameId
  - Domain status 更新為 VERIFIED
  - Domain 寫入 verifiedAt
- 後置（失敗）:
  - DNS 傳播率不足 50% → 錯誤訊息：`DNS propagation insufficient: A record {aPercent}%, CNAME {cnamePercent}%`
  - 網域配額已滿 → 錯誤訊息：`Domain quota exceeded: {used}/{total} verified domains`
  - Cloudflare API 錯誤 → 錯誤訊息：`Cloudflare API error: {message}`

### LinkDomainToWebsite
- **Actor**: User
- **Aggregate**: Domain, Website
- **Predecessors**: VerifyDNS
- **參數**: domainId, websiteId
- **Description**:
  - What: 用戶將已驗證的網域綁定至指定網站，系統非同步更新反向代理路由與 WordPress 網址設定
  - Why: 讓網站可以透過自訂網域存取，需要更新基礎設施（反向代理）與 WordPress 內部網址
  - When: 用戶的 DNS 已驗證通過，選擇要綁定的目標網站後

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
  - 用戶必須擁有該 Website
  - Domain status 必須為 VERIFIED
  - Website status 必須為 ACTIVE
  - 該 Website 尚未綁定其他網域（linkedDomain 為空）
- 前置（參數）:
  - domainId 必填
  - websiteId 必填
- 後置（狀態）:
  - 非同步執行綁定流程（透過工作佇列）：
    1. 新增反向代理路由（root domain + www）
    2. 更新 WordPress 網址設定（siteurl, home, search-replace）
    3. 更新 Domain：websiteId、linkedAt、status → LINKED
    4. 更新 Website：linkedDomain → domain 名稱
  - 綁定進度透過 SSE 即時推送

### UnlinkDomainFromWebsite
- **Actor**: User
- **Aggregate**: Domain, Website
- **Predecessors**: LinkDomainToWebsite
- **參數**: domainId
- **Description**:
  - What: 用戶解除網域與網站的綁定，系統非同步移除反向代理路由並還原 WordPress 網址
  - Why: 讓用戶可以將網域移至其他網站，或單純解除綁定
  - When: 用戶不再想用此網域綁定目前的網站時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
  - Domain status 必須為 LINKED
- 前置（參數）:
  - domainId 必填
- 後置（狀態）:
  - 非同步執行解綁流程（透過工作佇列）：
    1. 移除反向代理路由（root domain + www）
    2. 還原 WordPress 網址至子網域
    3. 更新 Domain：websiteId → null、linkedAt → null、status → VERIFIED
    4. 更新 Website：linkedDomain → null
  - 解綁進度透過 SSE 即時推送

### RelinkDomainToWebsite
- **Actor**: User
- **Aggregate**: Domain, Website
- **Predecessors**: LinkDomainToWebsite
- **參數**: domainId, newWebsiteId
- **Description**:
  - What: 用戶將已綁定的網域原子性地移轉至另一個網站，系統非同步完成舊網站解綁與新網站綁定
  - Why: 讓用戶可以一步完成網域移轉，避免手動 unlink + link 的中間狀態
  - When: 用戶想將自訂網域從一個網站移至另一個網站時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
  - 用戶必須擁有目標 Website
  - Domain status 必須為 LINKED
  - 目標 Website status 必須為 ACTIVE
  - 目標 Website 尚未綁定其他網域（linkedDomain 為空）
  - 目標 Website 不可與目前綁定的 Website 相同
- 前置（參數）:
  - domainId 必填
  - newWebsiteId 必填
- 後置（狀態）:
  - 非同步執行移轉流程（透過工作佇列）：
    1. 移除舊網站的反向代理路由
    2. 還原舊網站的 WordPress 網址至子網域
    3. 新增新網站的反向代理路由
    4. 更新新網站的 WordPress 網址
    5. 更新 Domain：websiteId → newWebsiteId、linkedAt → now
    6. 更新舊 Website：linkedDomain → null
    7. 更新新 Website：linkedDomain → domain 名稱
  - 移轉進度透過 SSE 即時推送

### DeleteDomain
- **Actor**: User
- **Aggregate**: Domain
- **Predecessors**: 無
- **參數**: domainId
- **Description**:
  - What: 用戶刪除已註冊的網域，系統清除 Cloudflare 主機名稱並軟刪除記錄
  - Why: 讓用戶移除不再需要的網域，釋放配額
  - When: 用戶決定不再使用某個自訂網域時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
  - Domain status 不可為 LINKED（必須先解綁才能刪除）
- 前置（參數）:
  - domainId 必填
- 後置（狀態）:
  - 若 Domain 有 cloudflareHostnameId，刪除 Cloudflare 自訂主機名稱
  - Domain 寫入 deletedAt（軟刪除）
  - 已驗證網域計數減少，釋放配額

## Read Models

### ListDomains
- **Actor**: User
- **Aggregates**: Domain
- **回傳欄位**: domains（每筆含 id, domain, status, websiteId, websiteName, linkedAt, createdAt）, total
- **Description**:
  - What: 查詢用戶擁有的所有網域清單
  - Why: 讓用戶總覽所有已註冊的網域及其狀態
  - When: 用戶進入網域管理頁面時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
- 前置（參數）:
  - 無
- 後置（回應）:
  - 回傳用戶所有未軟刪除的網域清單
  - 若 Domain 已綁定網站，附帶 websiteName
  - 若無網域，回傳空清單

### GetDomain
- **Actor**: User
- **Aggregates**: Domain
- **回傳欄位**: id, domain, status, verifiedAt, error, websiteId, websiteName, linkedAt, createdAt, updatedAt, setupInstructions
- **Description**:
  - What: 查詢單一網域的完整詳細資訊，包含 DNS 設定指引
  - Why: 讓用戶查看網域狀態、錯誤訊息、以及設定步驟
  - When: 用戶點擊某個網域查看詳情時

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
- 前置（參數）:
  - domainId 必填
- 後置（回應）:
  - 回傳 Domain 完整資訊
  - 若 status 為 PENDING_DNS，附帶 setupInstructions（A 記錄與 CNAME 記錄的設定指引）
  - 若已綁定網站，附帶 websiteName

### GetDomainQuota
- **Actor**: User
- **Aggregates**: Domain, User, Subscription
- **回傳欄位**: total, used, remaining
- **Description**:
  - What: 查詢用戶的網域配額資訊（總配額、已使用、剩餘）
  - Why: 讓用戶了解還能驗證多少個網域，決定是否需要升級方案
  - When: 用戶在網域管理頁面查看配額，或系統在驗證前預檢

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
- 前置（參數）:
  - 無
- 後置（回應）:
  - total = 2 + (用戶的付費網站數 × 2)
  - used = 用戶已驗證（VERIFIED 或 LINKED）的網域數
  - remaining = total - used

### DetectDNSProvider
- **Actor**: User
- **Aggregates**: 無（資料來自外部 DNS 查詢）
- **回傳欄位**: domain, provider, nameservers, dnsSettingsUrl, instructions
- **Description**:
  - What: 透過 nameserver 查詢偵測網域的 DNS 供應商（註冊商），回傳供應商專屬的設定指引
  - Why: 讓用戶知道去哪裡設定 DNS 記錄，降低設定門檻
  - When: 用戶輸入網域名稱後，系統自動偵測供應商

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
- 前置（參數）:
  - domain 必填，須為有效的網域格式
- 後置（回應）:
  - 回傳偵測到的供應商名稱（如 GoDaddy、Namecheap、Cloudflare、Route53 等）
  - 回傳 nameservers 清單
  - 回傳供應商的 DNS 設定頁面 URL
  - 回傳逐步設定說明
  - 若無法辨識供應商，回傳通用設定指引

### CheckDNSPropagation
- **Actor**: User
- **Aggregates**: Domain
- **回傳欄位**: domain, aRecord（propagation, expected, resolvers）, cnameRecord（propagation, expected, resolvers）, overallPropagation, readyToVerify
- **Description**:
  - What: 查詢 DNS 傳播狀態，透過多個公開 DNS 解析器確認 A 記錄與 CNAME 記錄的傳播率
  - Why: 讓用戶了解 DNS 設定是否已生效，判斷何時可以進行驗證
  - When: 用戶完成 DNS 設定後，反覆檢查傳播狀態

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
  - Domain status 必須為 PENDING_DNS
- 前置（參數）:
  - domainId 必填
- 後置（回應）:
  - 平行查詢 10 個公開 DNS 解析器（Google 8.8.8.8, Cloudflare 1.1.1.1, OpenDNS 等）
  - 回傳 A 記錄傳播率（0-100%）：root domain 是否正確指向 ingressIp
  - 回傳 CNAME 記錄傳播率（0-100%）：www 子網域是否正確指向 cnameTarget
  - readyToVerify = A 記錄或 CNAME 記錄任一傳播率 ≥ 50%

### GetLinkProgress
- **Actor**: User
- **Aggregates**: Domain
- **回傳欄位**: domainId, operation, currentStep, progressPercentage, status, error
- **Description**:
  - What: 透過 SSE 即時串流網域綁定操作的進度
  - Why: 綁定為非同步操作，用戶需要即時了解進度
  - When: 用戶觸發 LinkDomainToWebsite 後，前端訂閱進度串流

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
- 前置（參數）:
  - domainId 必填
- 後置（回應）:
  - SSE 串流推送綁定進度（步驟名稱、百分比、狀態）
  - 操作完成或失敗時關閉串流

### GetUnlinkProgress
- **Actor**: User
- **Aggregates**: Domain
- **回傳欄位**: domainId, operation, currentStep, progressPercentage, status, error
- **Description**:
  - What: 透過 SSE 即時串流網域解綁操作的進度
  - Why: 解綁為非同步操作，用戶需要即時了解進度
  - When: 用戶觸發 UnlinkDomainFromWebsite 後，前端訂閱進度串流

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
- 前置（參數）:
  - domainId 必填
- 後置（回應）:
  - SSE 串流推送解綁進度（步驟名稱、百分比、狀態）
  - 操作完成或失敗時關閉串流

### GetRelinkProgress
- **Actor**: User
- **Aggregates**: Domain
- **回傳欄位**: domainId, operation, currentStep, progressPercentage, status, error
- **Description**:
  - What: 透過 SSE 即時串流網域移轉操作的進度
  - Why: 移轉為非同步操作（涉及兩個網站），用戶需要即時了解進度
  - When: 用戶觸發 RelinkDomainToWebsite 後，前端訂閱進度串流

#### Rules
- 前置（狀態）:
  - 用戶必須已認證
  - 用戶必須擁有該 Domain
- 前置（參數）:
  - domainId 必填
- 後置（回應）:
  - SSE 串流推送移轉進度（步驟名稱、百分比、狀態）
  - 操作完成或失敗時關閉串流
