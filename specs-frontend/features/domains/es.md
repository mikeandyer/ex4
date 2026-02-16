# Frontend Event Storming: 網域管理

## 參考資源
- API 規範：specs/api.yml
- 實體規範：specs/erm.dbml

## UI Components

### DomainCard
> 在列表中顯示單一網域，呈現網域名稱、狀態與綁定的網站。

| 屬性 | 型別 | 說明 |
|------|------|------|
| domain | string | 網域名稱（例如 example.com） |
| status | DomainStatus | 目前狀態（PENDING_DNS, VERIFIED, LINKED, FAILED） |
| websiteName | string | 綁定的網站名稱（僅 LINKED） |

| 視覺狀態 | 說明 |
|----------|------|
| PENDING_DNS | 黃色標籤「等待 DNS 設定」，顯示「設定 DNS」操作 |
| VERIFIED | 藍色標籤「已驗證」，顯示「綁定網站」操作 |
| LINKED | 綠色標籤「已綁定」，顯示綁定的網站名稱 |
| FAILED | 紅色標籤「失敗」，顯示錯誤操作 |

### RegisterDomainForm
> 註冊新自訂網域的表單。

| 屬性 | 型別 | 說明 |
|------|------|------|
| domain | string | 網域名稱輸入（例如 example.com） |

| 視覺狀態 | 說明 |
|----------|------|
| idle | 網域輸入為空，提交按鈕啟用 |
| submitting | 提交按鈕停用並顯示旋轉圖示 |
| error | 顯示驗證錯誤（格式無效、已註冊） |

### DNSSetupInstructions
> 顯示網域驗證所需的 DNS 記錄設定。

| 屬性 | 型別 | 說明 |
|------|------|------|
| aRecord | object | A 記錄：主機名、值（IP 位址） |
| cnameRecord | object | CNAME 記錄：主機名（www）、值（目標） |
| provider | string | 偵測到的 DNS 供應商名稱 |
| dnsSettingsUrl | string | DNS 供應商設定頁面的連結 |

| 視覺狀態 | 說明 |
|----------|------|
| default | 顯示 A 記錄與 CNAME 記錄值，附複製按鈕 |
| with-provider | 顯示供應商名稱與 DNS 設定頁面的直接連結 |

### DNSPropagationStatus
> 顯示 A 記錄與 CNAME 記錄的即時 DNS 傳播進度。

| 屬性 | 型別 | 說明 |
|------|------|------|
| aRecordPropagation | integer | A 記錄傳播百分比（0-100） |
| cnamePropagation | integer | CNAME 記錄傳播百分比（0-100） |
| readyToVerify | boolean | 傳播是否足夠（>=50%） |

| 視覺狀態 | 說明 |
|----------|------|
| checking | 查詢 DNS 解析器中，顯示旋轉圖示 |
| insufficient | 進度條低於 50%，「驗證」按鈕停用 |
| ready | 進度條達到/超過 50%，「驗證」按鈕啟用 |

### DomainLinkProgress
> 非同步綁定/解綁/轉移操作的進度指示器（SSE 驅動）。

| 屬性 | 型別 | 說明 |
|------|------|------|
| operation | string | 操作類型（link, unlink, relink） |
| currentStep | string | 目前步驟名稱 |
| progressPercentage | integer | 進度 0-100 |
| status | string | 步驟狀態（in_progress, completed, failed） |
| error | string | 失敗時的錯誤訊息 |

| 視覺狀態 | 說明 |
|----------|------|
| in-progress | 動態進度條，顯示步驟標籤 |
| completed | 進度條滿格，綠色，成功訊息 |
| failed | 進度條停在失敗處，紅色，錯誤訊息 |

### DomainQuota
> 顯示用戶的網域配額使用狀況。

| 屬性 | 型別 | 說明 |
|------|------|------|
| total | integer | 允許的網域總數 |
| used | integer | 目前已驗證/已綁定的網域數 |
| remaining | integer | 剩餘配額 |

| 視覺狀態 | 說明 |
|----------|------|
| available | 顯示「已使用 X / Y 個網域」，綠色 |
| near-limit | 顯示「已使用 X / Y 個網域」，橘色警告 |
| exhausted | 顯示「網域數量已達上限」，紅色，註冊按鈕停用 |

## User Interactions

### RegisterDomain
- **Page**: 註冊網域
- **Component**: RegisterDomainForm
- **API Call**: POST /domains（from api.yml）
- **Predecessors**: 無
- **Description**:
  - What: 用戶輸入自訂網域名稱並註冊至系統
  - Why: 開始將自訂網域連接到自己的網站的流程
  - When: 用戶點擊「新增網域」並提交註冊表單

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 用戶必須在註冊網域頁面
- 前置（輸入驗證）:
  - 網域為必填
  - 網域格式必須有效（例如 example.com）
- 後置（視覺回饋）:
  - 成功時：顯示 DNS 設定指引（A 記錄與 CNAME 記錄值）
  - 格式無效（400）：顯示欄位錯誤「無效的網域格式」
  - 已註冊（409）：顯示錯誤「該網域已被註冊」
- 後置（導航/狀態）:
  - 成功時：用戶被導向網域詳情頁，顯示 DNS 設定指引

### CheckDNSPropagation
- **Page**: 網域詳情
- **Component**: DNSPropagationStatus
- **API Call**: POST /domains/{domain_id}/check-dns（from api.yml）
- **Predecessors**: RegisterDomain
- **Description**:
  - What: 用戶檢查 DNS 傳播狀態，確認 DNS 記錄是否已生效
  - Why: 確認 DNS 是否已準備好進行驗證（需 >=50% 傳播率）
  - When: 用戶在設定 DNS 記錄後，於網域詳情頁點擊「檢查 DNS」

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 網域狀態必須為 PENDING_DNS
- 前置（輸入驗證）:
  - 無（domain_id 來自 URL）
- 後置（視覺回饋）:
  - 顯示 A 記錄與 CNAME 的傳播百分比
  - readyToVerify=true 時：啟用「驗證」按鈕
  - readyToVerify=false 時：顯示「DNS 尚未傳播完成」訊息
- 後置（導航/狀態）:
  - 無（留在同一頁面，更新傳播狀態顯示）

### VerifyDNS
- **Page**: 網域詳情
- **Component**: DNSPropagationStatus
- **API Call**: POST /domains/{domain_id}/verify-dns（from api.yml）
- **Predecessors**: CheckDNSPropagation
- **Description**:
  - What: 用戶觸發 DNS 驗證並建立 Cloudflare 自訂主機名
  - Why: 完成 DNS 設定，將網域狀態推進至 VERIFIED
  - When: 用戶在 DNS 傳播達到 >=50% 後點擊「驗證」按鈕

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 網域狀態必須為 PENDING_DNS
  - DNS 傳播必須足夠（readyToVerify=true）
- 前置（輸入驗證）:
  - 無（domain_id 來自 URL）
- 後置（視覺回饋）:
  - 成功時：顯示提示「網域驗證成功」，狀態標籤更新為 VERIFIED
  - 傳播不足（403）：顯示錯誤「DNS 傳播尚不足夠」
  - 配額超限（403）：顯示錯誤「網域配額已達上限」
- 後置（導航/狀態）:
  - 成功時：網域狀態更新為 VERIFIED，「綁定網站」選項變為可用

### LinkDomain
- **Page**: 網域詳情
- **Component**: DomainLinkProgress
- **API Call**: POST /domains/{domain_id}/link（from api.yml）, GET /domains/{domain_id}/link-progress（SSE）
- **Predecessors**: VerifyDNS
- **Description**:
  - What: 用戶將已驗證的網域綁定到一個啟用中的網站，操作非同步執行並透過 SSE 更新進度
  - Why: 讓網站可以透過自訂網域存取
  - When: 用戶在網域詳情頁從下拉選單選擇網站並點擊「綁定」

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 網域狀態必須為 VERIFIED
- 前置（輸入驗證）:
  - websiteId 為必填（從用戶 ACTIVE 狀態的網站下拉選單中選取）
  - 目標網站不可已有其他綁定的網域
- 後置（視覺回饋）:
  - 顯示 DomainLinkProgress，即時更新步驟（SSE）
  - 完成時：顯示提示「網域綁定成功」，狀態更新為 LINKED
  - 失敗時：顯示失敗步驟的錯誤訊息
- 後置（導航/狀態）:
  - 完成時：網域狀態更新為 LINKED，顯示綁定的網站資訊

### UnlinkDomain
- **Page**: 網域詳情
- **Component**: DomainLinkProgress
- **API Call**: POST /domains/{domain_id}/unlink（from api.yml）, GET /domains/{domain_id}/unlink-progress（SSE）
- **Predecessors**: LinkDomain
- **Description**:
  - What: 用戶將網域從目前綁定的網站解綁，操作非同步執行
  - Why: 斷開自訂網域與網站的連結（例如準備綁定到其他網站或刪除網域前）
  - When: 用戶在 LINKED 狀態的網域詳情頁點擊「解綁」按鈕

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 網域狀態必須為 LINKED
- 前置（輸入驗證）:
  - 無（domain_id 來自 URL）
- 後置（視覺回饋）:
  - 顯示 DomainLinkProgress，即時更新步驟（SSE）
  - 完成時：顯示提示「網域已解綁」，狀態更新為 VERIFIED
  - 失敗時：顯示失敗步驟的錯誤訊息
- 後置（導航/狀態）:
  - 完成時：網域狀態恢復為 VERIFIED

### RelinkDomain
- **Page**: 網域詳情
- **Component**: DomainLinkProgress
- **API Call**: POST /domains/{domain_id}/relink（from api.yml）, GET /domains/{domain_id}/relink-progress（SSE）
- **Predecessors**: LinkDomain
- **Description**:
  - What: 用戶將已綁定的網域轉移到另一個網站，操作非同步執行
  - Why: 將自訂網域搬到不同的網站，無需手動解綁再重新綁定
  - When: 用戶點擊「轉移至其他網站」並選擇目標網站

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 網域狀態必須為 LINKED
- 前置（輸入驗證）:
  - newWebsiteId 為必填（從下拉選單選取）
  - 目標網站必須為 ACTIVE 狀態且無其他綁定的網域
  - 目標網站必須與目前綁定的網站不同
- 後置（視覺回饋）:
  - 顯示 DomainLinkProgress，即時更新步驟（SSE）
  - 完成時：顯示提示「網域轉移成功」
  - 失敗時：顯示失敗步驟的錯誤訊息
- 後置（導航/狀態）:
  - 完成時：網域詳情更新為顯示新綁定的網站

### DeleteDomain
- **Page**: 網域詳情
- **Component**: 無（確認對話框）
- **API Call**: DELETE /domains/{domain_id}（from api.yml）
- **Predecessors**: 無
- **Description**:
  - What: 用戶永久刪除一筆網域記錄
  - Why: 移除不再需要的網域
  - When: 用戶在網域詳情頁點擊「刪除」按鈕

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 網域狀態不可為 LINKED（須先解綁）
- 前置（輸入驗證）:
  - 無（domain_id 來自 URL）
- 後置（視覺回饋）:
  - 成功時：顯示提示「網域已刪除」
  - 仍在綁定中（403）：顯示錯誤「請先解綁網域再刪除」
- 後置（導航/狀態）:
  - 成功時：用戶被導向網域列表頁面

## Page Views

### DomainListPage
- **Route**: /domains
- **Components**: DomainCard, DomainQuota
- **API Calls**: GET /domains, GET /domains/quota（from api.yml）
- **Description**:
  - What: 顯示用戶註冊的所有自訂網域，及配額使用狀況
  - Why: 讓用戶總覽所有網域並快速進入管理
  - When: 用戶導航至網域管理區域

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
- 後置（視覺回饋）:
  - 顯示 DomainQuota 配額摘要
  - 顯示 DomainCard 列表（網域名稱、狀態、綁定的網站）
  - 無網域時：顯示空狀態提示
  - 配額已滿時：停用「新增網域」按鈕

### RegisterDomainPage
- **Route**: /domains/new
- **Components**: RegisterDomainForm
- **API Calls**: POST /domains（from api.yml）
- **Description**:
  - What: 顯示註冊新自訂網域的表單
  - Why: 讓用戶輸入網域名稱並開始設定流程
  - When: 用戶從網域列表頁點擊「新增網域」

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
- 後置（視覺回饋）:
  - 顯示 RegisterDomainForm
  - 成功時：導向網域詳情頁並顯示 DNS 設定指引

### DomainDetailPage
- **Route**: /domains/:id
- **Components**: DNSSetupInstructions, DNSPropagationStatus, DomainLinkProgress
- **API Calls**: GET /domains/{domain_id}（from api.yml）
- **Description**:
  - What: 顯示網域的詳細資訊，包含 DNS 設定指引、傳播狀態、綁定操作
  - Why: 引導用戶逐步完成 DNS 設定與網域綁定流程
  - When: 用戶點擊網域卡片，或註冊網域後被導向此頁

#### Rules
- 前置（頁面狀態）:
  - 用戶必須已登入
  - 網域必須存在且屬於該用戶
- 後置（視覺回饋）:
  - PENDING_DNS：顯示 DNSSetupInstructions、「檢查 DNS」按鈕、DNSPropagationStatus
  - VERIFIED：顯示「綁定網站」下拉選單與按鈕
  - LINKED：顯示綁定的網站資訊、「解綁」與「轉移」按鈕
  - 找不到（404）：顯示「找不到該網域」訊息
