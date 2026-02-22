# Event Storming: Block Directory Items Domain Services

> 本 ES 探索的是 Block Directory Items 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/block-directory-items/` 下各 `.feature` 檔案。

---

## Actors

- **BlockDirectoryItemsController** [系統]: Block Directory Items REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### BlockDirectoryItem
> 區塊目錄項目，代表從外部區塊目錄（WordPress.org）搜尋到的區塊外掛資訊。此 Aggregate 為唯讀、非持久化的查詢結果物件，不寫入本地資料庫。

| 屬性 | 說明 |
|------|------|
| `name` | 區塊名稱（namespace/name 格式），從外掛的 blocks 欄位提取 |
| `title` | 外掛標題 |
| `description` | 外掛描述 |
| `id` | 外掛 slug，作為唯一識別碼 |
| `rating` | 評分（0-100） |
| `rating_count` | 評分次數 |
| `active_installs` | 活躍安裝數 |
| `author_block_rating` | 作者的區塊平均評分 |
| `author_block_count` | 作者的區塊總數 |
| `author` | 作者名稱 |
| `icon` | 圖示 URL |
| `last_updated` | 最後更新日期（ISO 8601 格式） |
| `humanized_updated` | 人類可讀的更新時間（如 "1 month ago"） |

---

## Search Block Directory Items 領域服務

> 描述父層 `SearchBlockDirectoryItems` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckSearchPermissions
- **Actor**: BlockDirectoryItemsController
- **Aggregate**: BlockDirectoryItem
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備搜尋區塊目錄的權限。僅 Administrator 具備安裝外掛的能力，因此僅 Administrator 可執行搜尋。
  - Why: 搜尋結果的用途是安裝區塊外掛，因此需限制為具備安裝權限的角色，避免非授權角色觸發外部目錄查詢。
  - When: BlockDirectoryItemsController 收到搜尋區塊目錄的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateSearchInput
- **Actor**: BlockDirectoryItemsController
- **Aggregate**: BlockDirectoryItem
- **參數**: `term`, `page`, `per_page`
- **Description**:
  - What: 系統驗證搜尋請求的輸入參數，包含必填的搜尋關鍵字 `term`、分頁頁碼 `page`、每頁筆數 `per_page`。
  - Why: 在發送外部目錄查詢前確保所有輸入合法，避免無效的外部請求。
  - When: 系統需驗證搜尋區塊目錄請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `term` 為必填，不可為空字串，否則操作失敗（term parameter is required）
  - `page` 若提供，必須為正整數，最小值為 1；預設為 1
  - `per_page` 若提供，必須為正整數，最小值為 1，最大值為 100；預設為 10
- 後置（狀態）:
  - 無

---

#### QueryExternalBlockDirectory
- **Actor**: BlockDirectoryItemsController
- **Aggregate**: BlockDirectoryItem
- **參數**: `term`, `page`, `per_page`, `context`
- **Description**:
  - What: 系統向外部區塊目錄發送搜尋請求，取得符合關鍵字的區塊外掛清單，並將結果映射為 BlockDirectoryItem 物件陣列。每次搜尋均發送新請求，不快取搜尋結果。回應包含分頁資訊（總筆數與總頁數）。
  - Why: 區塊目錄資料來自外部服務，系統需代理搜尋請求並將外部回應轉換為標準化的領域物件格式。
  - When: 系統需向外部區塊目錄查詢符合搜尋條件的區塊外掛。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 依 `term` 關鍵字搜尋外部區塊目錄，回傳符合條件的區塊外掛清單
  - 每筆結果映射為 BlockDirectoryItem，包含 `name`、`title`、`description`、`id`、`rating`、`rating_count`、`active_installs`、`author_block_rating`、`author_block_count`、`author`、`icon`、`last_updated`、`humanized_updated` 欄位
  - 支援分頁：預設每頁 10 筆，page 預設為 1
  - 回應包含符合條件的總筆數（total）與總頁數（total_pages）
  - 無符合結果時回傳空陣列，total 為 0
  - 超出頁碼範圍時回傳空陣列
  - 無狀態變更（唯讀操作，不寫入本地資料庫）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckSearchPermissions + ValidateSearchInput + QueryExternalBlockDirectory | `block-directory-items-search-items.feature` | GET `/wp/v2/block-directory/search` |
