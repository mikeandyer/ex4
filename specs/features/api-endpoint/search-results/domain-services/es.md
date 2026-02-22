# Event Storming: Search Results Domain Services

> 本 ES 探索的是 Search Results 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/search-results/` 下各 `.feature` 檔案。

---

## Actors

- **SearchResultsController** [系統]: Search Results REST API 控制器。負責接收 HTTP 請求，並將業務參數委派給對應的 Domain Service 執行。此端點為公開端點，不需認證即可搜尋已發布的公開內容。

---

## Aggregates

### SearchResult
> 搜尋結果項目，為唯讀的聚合檢視。每筆搜尋結果代表一個符合搜尋條件的公開內容項目（文章、頁面、分類、標籤或文章格式）。SearchResult 本身不持久化，而是從其他 Aggregate（Post、Page、Term 等）即時查詢組合而成。

| 屬性 | 說明 |
|------|------|
| `id` | 結果項目的 ID，對應來源資源的 ID |
| `title` | 結果項目的標題 |
| `url` | 結果項目的前台 URL |
| `type` | 搜尋類型：`post`（文章與頁面）、`term`（分類與標籤）、`post-format`（文章格式） |
| `subtype` | 子類型：`post`、`page`、`category`、`post_tag` 等，進一步描述來源資源的具體類型 |

---

## List Search Results 領域服務

> 描述父層 `ListSearchResults` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ValidateSearchInput
- **Actor**: SearchResultsController
- **Aggregate**: SearchResult
- **參數**: search, type, subtype, page, per_page, include, exclude, context
- **Description**:
  - What: 系統驗證搜尋請求的所有輸入參數，包含 search 關鍵字必填檢查、type 與 subtype 的有效性、分頁參數範圍、以及 context 的有效性。
  - Why: 在實際執行搜尋前確保所有輸入合法，避免無效查詢消耗系統資源。
  - When: SearchResultsController 收到搜尋請求後，呼叫本服務驗證輸入參數。

##### Rules
- 前置（狀態）:
  - 無（公開端點，不需認證）
- 前置（參數）:
  - `search` 為必填，不得為空字串，否則操作失敗（search parameter is required）
  - `type` 若提供，必須為 `post`、`term`、`post-format` 其中之一；預設為 `post`
  - `subtype` 若提供，必須為有效值（如 `any`、`post`、`page`、`category`、`post_tag`）；預設為 `any`
  - `per_page` 若提供，不得超過 100，否則操作失敗（per_page must not exceed 100）；預設為 10
  - `page` 若提供，必須為正整數；預設為 1
  - `context` 若提供，必須為 `view` 或 `embed` 其中之一；預設為 `view`
- 後置（狀態）:
  - 無

---

#### ExecuteSearch
- **Actor**: SearchResultsController
- **Aggregate**: SearchResult
- **參數**: search, type, subtype, include, exclude
- **Description**:
  - What: 系統根據 `type` 參數選擇對應的搜尋處理器，僅搜尋已發布（publish）的公開內容，並套用 subtype、include、exclude 等篩選條件。Post 搜尋處理器搜尋文章與頁面，Term 搜尋處理器搜尋分類與標籤，Post-Format 搜尋處理器搜尋文章格式。
  - Why: 搜尋功能需支援多種內容類型與篩選維度，需依據 type 分派至對應處理器，並確保僅回傳公開內容，不洩漏 draft、private、trash 等非公開狀態的資料。
  - When: 系統需對公開內容執行關鍵字搜尋。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `type` 為 `post`（預設）時，僅搜尋已發布的文章與頁面
  - `type` 為 `term` 時，僅搜尋公開的分類與標籤
  - `type` 為 `post-format` 時，搜尋文章格式
  - `subtype` 為 `any` 時，搜尋該 type 下所有子類型（例如 type=post 時搜尋 post + page）
  - `subtype` 為特定值時，僅搜尋該子類型（如 `post` 僅搜尋文章，`page` 僅搜尋頁面，`category` 僅搜尋分類，`post_tag` 僅搜尋標籤）
  - 指定 `include` 時，結果僅包含指定 ID 的項目
  - 指定 `exclude` 時，結果排除指定 ID 的項目
  - 搜尋結果絕不包含 draft、private、trash 等非公開狀態的內容

---

#### BuildPaginatedSearchResponse
- **Actor**: SearchResultsController
- **Aggregate**: SearchResult
- **參數**: searchResultIds, page, per_page, context
- **Description**:
  - What: 系統對搜尋結果集合執行分頁，並依 context（view / embed）對每筆結果的回應欄位進行過濾，同時計算總筆數與總頁數。
  - Why: 搜尋結果需支援分頁機制以控制回應大小，並提供總筆數與總頁數資訊。不同 context 需要不同的欄位範圍。
  - When: 系統需對搜尋結果集合進行分頁組裝，並依 context 過濾各項目的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `per_page` 預設為 10
  - `page` 預設為 1
  - 超出頁碼範圍時回傳空陣列（不視為錯誤）
  - 回應應包含符合條件的總筆數（total）
  - 回應應包含總頁數（total_pages = ceil(total / per_page)）
  - `view` context（預設）：每筆結果回傳 `id`、`title`、`url`、`type`、`subtype`
  - `embed` context：每筆結果僅回傳 `id`、`title`、`url`

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| ValidateSearchInput | `search-results-list-search-results.feature` | GET `/wp/v2/search` |
| ExecuteSearch | `search-results-list-search-results.feature` | GET `/wp/v2/search` |
| BuildPaginatedSearchResponse | `search-results-list-search-results.feature` | GET `/wp/v2/search` |
