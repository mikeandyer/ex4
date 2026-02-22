# Event Storming: URL Details Domain Services

> 本 ES 探索的是 URL Details 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/url-details/` 下各 `.feature` 檔案。

---

## Actors

- **UrlDetailsController** [系統]: URL Details REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### UrlMetadata
> 遠端網址的中繼資料快照，由系統擷取目標 URL 的 HTML 後解析取得。結果以快取形式暫存，有效期 1 小時。所有欄位皆為唯讀，不可由外部寫入。

| 屬性 | 說明 |
|------|------|
| `title` | 網頁標題，從 `<title>` 標籤擷取；目標網頁缺少時為空字串 |
| `icon` | 網站圖示 URL，從 `<link rel="icon">` 擷取；目標網頁缺少時為空字串 |
| `description` | 網頁描述，從 `<meta name="description">` 或 `og:description` 擷取；目標網頁缺少時為空字串 |
| `image` | 預覽圖片 URL，從 `og:image` 擷取；目標網頁缺少時為空字串 |

---

## Get URL Details 領域服務

> 描述父層 `GetUrlDetails` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckGetUrlDetailsPermissions
- **Actor**: UrlDetailsController
- **Aggregate**: UrlMetadata
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備擷取遠端網址中繼資料的權限。需為已認證用戶，且角色為 Contributor 以上。
  - Why: URL Details 涉及對外部網址的伺服器端請求，需確保僅具備內容編輯能力的用戶可觸發此操作，避免未授權用戶濫用系統資源。
  - When: UrlDetailsController 收到取得網址詳細資訊的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateUrlInput
- **Actor**: UrlDetailsController
- **Aggregate**: UrlMetadata
- **參數**: `url`
- **Description**:
  - What: 系統驗證 `url` 參數的合法性，包含必填檢查、空字串檢查、以及 URL 格式安全性驗證（拒絕無效格式、內部 IP 等不安全 URL）。
  - Why: 在發送遠端請求前確保 URL 合法且安全，防止 SSRF（Server-Side Request Forgery）攻擊或對無效目標發送請求。
  - When: 系統需驗證取得網址詳細資訊請求的 URL 參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `url` 為必填，未提供時操作失敗（url is required）
  - `url` 不得為空字串，空字串時操作失敗（url is required）
  - `url` 必須為合法的 URL 格式，無效格式時操作失敗（invalid url format）
- 後置（狀態）:
  - 無

---

#### FetchAndParseUrlMetadata
- **Actor**: UrlDetailsController
- **Aggregate**: UrlMetadata
- **參數**: `url`
- **Description**:
  - What: 系統擷取目標 URL 的 HTML 內容並解析中繼資料。先查詢快取（以 URL hash 為鍵），快取命中則直接回傳；快取未命中則發送遠端請求取得 HTML，從 `<head>` 區段解析 title、icon、description、image 四項中繼資料，並將結果寫入快取（有效期 1 小時）。缺失的中繼資料對應欄位為空字串。
  - Why: 此為 URL Details 的核心操作，需從遠端網頁提取結構化的中繼資料以供區塊編輯器產生豐富的連結預覽。快取機制可減少重複的遠端請求。
  - When: 系統需擷取並解析遠端網址的中繼資料。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 快取命中時，直接回傳快取結果，不發送遠端請求
  - 快取未命中時，向目標 URL 發送遠端請求
  - 遠端請求失敗（網路錯誤、超時、目標無法存取）時，操作失敗（unable to retrieve url details）
  - 成功擷取後，從 HTML `<head>` 區段解析 title（`<title>` 標籤）、icon（`<link rel="icon">`）、description（`<meta name="description">` 或 `og:description`）、image（`og:image`）
  - 目標網頁缺少某項中繼資料時，對應欄位為空字串
  - 解析結果寫入快取，有效期 1 小時
  - 所有回傳欄位為唯讀

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckGetUrlDetailsPermissions | `url-details-get-url-details.feature` | GET `/wp/v2/url-details` |
| ValidateUrlInput | `url-details-get-url-details.feature` | GET `/wp/v2/url-details` |
| FetchAndParseUrlMetadata | `url-details-get-url-details.feature` | GET `/wp/v2/url-details` |
