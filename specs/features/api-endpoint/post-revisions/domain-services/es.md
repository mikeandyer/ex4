# Event Storming: Post Revisions Domain Services

> 本 ES 探索的是 Post Revisions 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/post-revisions/` 下各 `.feature` 檔案。

---

## Actors

- **PostRevisionsController** [系統]: Post Revisions REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### PostRevision

> 文章修訂版本記錄，從屬於一篇父文章。每當文章內容被修改時，系統可建立修訂版本以保留歷史記錄。修訂版本本身為唯讀快照，僅可被查詢或永久刪除（不支援回收桶）。自動儲存（Autosave）為修訂版本的一種特殊類型，每位用戶對每篇文章僅保留一份。

| 屬性 | 說明 |
|------|------|
| `id` | 修訂版本的唯一識別碼，由系統自動產生 |
| `author` | 建立此修訂版本的用戶 ID |
| `date` | 修訂版本的建立時間（本地時間，ISO 8601 格式） |
| `date_gmt` | 修訂版本的建立時間（GMT，ISO 8601 格式） |
| `modified` | 修訂版本的最後修改時間（本地時間） |
| `modified_gmt` | 修訂版本的最後修改時間（GMT） |
| `parent` | 所屬父文章的 ID |
| `slug` | 修訂版本的 slug |
| `guid` | 修訂版本的全域唯一識別符 |
| `title` | 修訂版本的標題，包含 `rendered`（HTML）與 `raw`（純文字）格式 |
| `content` | 修訂版本的內容，包含 `rendered`（HTML）與 `raw`（純文字）格式 |
| `excerpt` | 修訂版本的摘要，包含 `rendered`（HTML）與 `raw`（純文字）格式 |

---

## List Revisions 領域服務

> 描述父層 `ListRevisions` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListRevisionPermissions
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `requester_id`, `requester_role`, `parent_post_id`
- **Description**:
  - What: 系統驗證請求者是否具備查詢指定文章修訂版本列表的權限。需具備父文章的編輯權限：Author 可查詢自己文章的修訂版本，Editor 以上可查詢任何文章的修訂版本。
  - Why: 修訂版本包含文章的歷史編輯內容，需確保請求者對父文章有編輯權限才能存取。
  - When: PostRevisionsController 收到查詢修訂版本列表的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 父文章（`parent_post_id`）必須存在，否則操作失敗（post not found）
  - `requester_id` 必須為父文章作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ApplyRevisionQueryFilters
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `parent_post_id`, `include`（可選）, `exclude`（可選）, `search`（可選）
- **Description**:
  - What: 系統對指定父文章的修訂版本集合套用查詢條件進行篩選，包含指定 ID 包含（include）、排除（exclude）、以及關鍵字搜尋（search，搜尋標題與內容）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集。
  - When: 系統需對修訂版本集合套用查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 指定 `include` 時，結果僅包含指定 ID 的修訂版本
  - 指定 `exclude` 時，結果排除指定 ID 的修訂版本
  - 指定 `search` 時，對標題與內容進行關鍵字搜尋

---

#### BuildPaginatedRevisionResponse
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `revision_ids`, `page`（可選，預設 1）, `per_page`（可選，預設 10）, `offset`（可選）, `orderby`（可選，預設 `date`）, `order`（可選，預設 `desc`）, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統對修訂版本集合執行排序、分頁，並依 `context`（view / edit / embed）對每筆修訂版本的回應欄位進行過濾。回應包含總筆數與總頁數資訊。
  - Why: 修訂版本列表需支援多種排序方式與分頁機制，並依 context 決定各修訂版本的欄位可見度。
  - When: 系統需對修訂版本集合進行排序、分頁組裝並依 context 過濾回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
  - `orderby` 必須為 `date`、`id`、`slug`、`include`、`relevance`、`include_slugs`、`title` 之一
  - `order` 必須為 `asc` 或 `desc`
  - `context` 若提供，必須為 `view`、`edit`、`embed` 之一
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `per_page` 預設為 10，`page` 預設為 1
  - `orderby` 預設為 `date`，`order` 預設為 `desc`
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - `orderby` 為 `date` 時，依建立日期排序
  - `orderby` 為 `id` 時，依修訂版本 ID 排序
  - `orderby` 為 `slug` 時，依 slug 排序
  - 回應包含符合條件的修訂版本總筆數
  - 回應包含總頁數（= ceil(total / per_page)）
  - 無修訂版本時回傳空列表
  - `view` context 回傳 `rendered` 欄位（`id`、`author`、`date`、`date_gmt`、`modified`、`modified_gmt`、`parent`、`slug`、`guid`、`title` rendered、`content` rendered、`excerpt` rendered）
  - `edit` context 回傳所有欄位，含 `raw`（`title` raw、`content` raw、`excerpt` raw）
  - `embed` context 僅回傳精簡欄位（`id`、`author`、`date`、`parent`、`slug`、`title` rendered、`excerpt` rendered）

---

## Get Revision 領域服務

> 描述父層 `GetRevision` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetRevisionPermissions
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `requester_id`, `requester_role`, `parent_post_id`
- **Description**:
  - What: 系統驗證請求者是否具備取得指定修訂版本的權限。權限檢查基於父文章的編輯權限。
  - Why: 確保請求者對父文章有編輯權限才能存取其修訂版本的詳細資訊。
  - When: PostRevisionsController 收到取得單一修訂版本的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 父文章（`parent_post_id`）必須存在，否則操作失敗（post not found）
  - `requester_id` 必須為父文章作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveRevisionAndFilterByContext
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `parent_post_id`, `revision_id`, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統查找指定的修訂版本，驗證其存在性與父子關係，並根據 `context` 參數過濾回傳欄位。
  - Why: 修訂版本必須屬於指定的父文章，且不同 context 需要不同的欄位範圍。
  - When: 系統需取得特定修訂版本的資訊並依 context 過濾回傳欄位。

##### Rules
- 前置（狀態）:
  - 修訂版本（`revision_id`）必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須等於 `parent_post_id`，否則操作失敗（revision not found）
- 前置（參數）:
  - `context` 若提供，必須為 `view`、`edit`、`embed` 之一
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `view` context 回傳欄位：`id`、`author`、`date`、`date_gmt`、`modified`、`modified_gmt`、`parent`、`slug`、`guid`、`title` rendered、`content` rendered、`excerpt` rendered
  - `edit` context 回傳所有欄位，含 `title` raw、`content` raw、`excerpt` raw
  - `embed` context 僅回傳精簡欄位：`id`、`author`、`date`、`parent`、`slug`、`title` rendered、`excerpt` rendered

---

## Delete Revision 領域服務

> 描述父層 `DeleteRevision` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeleteRevisionPermissions
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `requester_id`, `requester_role`, `parent_post_id`
- **Description**:
  - What: 系統驗證請求者是否具備刪除指定修訂版本的權限。需具備父文章的刪除權限：Author 可刪除自己文章的修訂版本，Editor 以上可刪除任何文章的修訂版本。
  - Why: 修訂版本的刪除是不可逆操作，需確保請求者有足夠權限。
  - When: PostRevisionsController 收到刪除修訂版本的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 父文章（`parent_post_id`）必須存在，否則操作失敗（post not found）
  - `requester_id` 必須為父文章作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ForceDeleteRevision
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `parent_post_id`, `revision_id`, `force`
- **Description**:
  - What: 系統永久刪除指定的修訂版本。修訂版本不支援回收桶機制，必須以 `force=true` 執行永久刪除。刪除修訂版本不會影響父文章的任何狀態。
  - Why: 提供清理不需要歷史記錄的能力。由於修訂版本是不可編輯的歷史快照，不適用軟刪除，故僅支援永久刪除。
  - When: 系統需永久刪除指定的修訂版本。

##### Rules
- 前置（狀態）:
  - 修訂版本（`revision_id`）必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須等於 `parent_post_id`，否則操作失敗（revision not found）
- 前置（參數）:
  - `force` 必須為 `true`，否則操作失敗（revisions do not support trashing）
- 後置（狀態）:
  - 修訂版本從系統中永久移除，無法復原
  - 修訂版本的關聯中繼資料一併移除
  - 父文章不受任何影響（內容、狀態均不變）
  - 刪除後以相同 `revision_id` 查詢，視為資源不存在
  - 回傳被刪除修訂版本的資訊（`id`、`parent` 等）

---

## Create Autosave 領域服務

> 描述父層 `CreateAutosave` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckCreateAutosavePermissions
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `requester_id`, `requester_role`, `parent_post_id`
- **Description**:
  - What: 系統驗證請求者是否具備為指定文章建立自動儲存的權限。需具備父文章的編輯權限。
  - Why: 自動儲存會產生修訂版本記錄，需確保請求者對父文章有編輯權限。
  - When: PostRevisionsController 收到建立自動儲存的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 父文章（`parent_post_id`）必須存在，否則操作失敗（post not found）
  - `requester_id` 必須為父文章作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### SaveAutosaveRevision
- **Actor**: PostRevisionsController
- **Aggregate**: PostRevision
- **參數**: `parent_post_id`, `requester_id`, `title`（可選）, `content`（可選）, `excerpt`（可選）
- **Description**:
  - What: 系統為指定文章建立或更新自動儲存修訂版本。每位用戶對每篇文章僅保留一份自動儲存；若該用戶已有自動儲存，新的儲存會覆蓋舊的。自動儲存不會影響父文章的已發布內容。
  - Why: 讓編輯過程中的變更能被暫存，在不影響已發布內容的前提下保留最新的編輯狀態，防止意外丟失未儲存的工作。
  - When: 系統需暫存用戶在編輯過程中的變更。

##### Rules
- 前置（狀態）:
  - 父文章必須存在
- 前置（參數）:
  - `title`、`content`、`excerpt` 均為可選，但至少需提供其中之一
- 後置（狀態）:
  - 若該用戶對該文章無既有自動儲存，建立新的自動儲存修訂版本
  - 若該用戶對該文章已有自動儲存，覆蓋既有的自動儲存記錄
  - 自動儲存的 `parent` 設為父文章 ID
  - 自動儲存的 `author` 設為請求者 ID
  - 父文章的已發布內容（標題、內容、摘要、狀態等）不受影響
  - 回傳自動儲存修訂版本的資訊（含 `title`、`content`、`parent` 等）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckListRevisionPermissions, ApplyRevisionQueryFilters, BuildPaginatedRevisionResponse | `post-revisions-list-revisions.feature` | GET `/wp/v2/posts/{parent}/revisions` |
| CheckGetRevisionPermissions, ResolveRevisionAndFilterByContext | `post-revisions-get-revision.feature` | GET `/wp/v2/posts/{parent}/revisions/{id}` |
| CheckDeleteRevisionPermissions, ForceDeleteRevision | `post-revisions-delete-revision.feature` | DELETE `/wp/v2/posts/{parent}/revisions/{id}` |
| CheckCreateAutosavePermissions, SaveAutosaveRevision | `post-revisions-create-autosave.feature` | POST `/wp/v2/posts/{parent}/autosaves` |
