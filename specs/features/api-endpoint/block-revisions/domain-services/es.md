# Event Storming: Block Revisions Domain Services

> 本 ES 探索的是 Block Revisions 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/block-revisions/` 下各 `.feature` 檔案。

---

## Actors

- **BlockRevisionsController** [系統]: Block Revisions REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### BlockRevision
> 區塊修訂版本，代表可重複使用區塊（wp_block）的歷史變更記錄。每筆修訂版本記錄區塊在某個時間點的標題與內容快照。區塊修訂版本與文章/頁面修訂版本的差異在於不包含 excerpt（摘要）欄位。

| 屬性 | 說明 |
|------|------|
| `id` | 修訂版本的唯一識別碼 |
| `author` | 建立此修訂版本的用戶 ID |
| `date` | 修訂版本建立日期（ISO 8601 格式） |
| `date_gmt` | 修訂版本建立日期（GMT 時區，ISO 8601 格式） |
| `modified` | 修訂版本最後修改日期（ISO 8601 格式） |
| `modified_gmt` | 修訂版本最後修改日期（GMT 時區，ISO 8601 格式） |
| `parent` | 父區塊的 ID |
| `slug` | 修訂版本的 slug |
| `guid` | 修訂版本的全域唯一識別碼 |
| `title` | 修訂版本的標題（含 rendered 與 raw） |
| `content` | 修訂版本的區塊標記內容（含 rendered 與 raw） |

---

## List Block Revisions 領域服務

> 描述父層 `ListBlockRevisions` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `requester_id`, `requester_role`, `parent_block_id`, `parent_block_author`
- **Description**:
  - What: 系統驗證請求者是否具備查詢指定區塊修訂版本列表的權限。權限基於父區塊的編輯權限：Author 僅可查詢自己區塊的修訂版本，Editor 以上可查詢任何區塊的修訂版本。
  - Why: 修訂版本包含區塊的歷史內容，存取權限需與父區塊的編輯權限一致，避免未授權用戶查看他人區塊的變更歷史。
  - When: BlockRevisionsController 收到查詢區塊修訂版本列表的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - 父區塊（`parent_block_id`）必須存在，否則操作失敗（block not found）
  - `requester_id` 必須為父區塊作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ApplyRevisionQueryFilters
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `parent_block_id`, `include`, `exclude`, `search`
- **Description**:
  - What: 系統對指定父區塊的修訂版本集合套用查詢篩選條件，包含依修訂版本 ID 包含/排除（include/exclude），以及依關鍵字搜尋標題與內容（search）。
  - Why: 修訂版本列表支援多種篩選維度，需逐一套用各查詢條件以縮小結果集。
  - When: 系統需對修訂版本集合套用篩選條件。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 結果僅包含屬於指定父區塊（`parent_block_id`）的修訂版本
  - 指定 `include` 時，結果僅包含指定 ID 的修訂版本
  - 指定 `exclude` 時，結果排除指定 ID 的修訂版本
  - 指定 `search` 時，對標題與內容進行全文搜尋，回傳匹配的修訂版本

---

#### BuildPaginatedRevisionResponse
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `revision_ids`, `page`, `per_page`, `offset`, `orderby`, `order`, `context`
- **Description**:
  - What: 系統對修訂版本 ID 集合執行排序、分頁，並依 context（view / edit / embed）對每筆修訂版本的回應欄位進行過濾。
  - Why: 修訂版本列表需支援多種排序方式與分頁機制，並提供總筆數與總頁數資訊。列表中每筆修訂版本的欄位可見度依 context 決定。
  - When: 系統需對修訂版本 ID 集合進行排序、分頁組裝，並依 context 過濾各修訂版本的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - `orderby` 預設為 date，`order` 預設為 desc
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - `orderby` 為 date 時，依建立日期排序
  - `orderby` 為 id 時，依修訂版本 ID 排序
  - `orderby` 為 slug 時，依 slug 排序
  - `orderby` 為 include 時，依 include 陣列中的 ID 順序排列
  - `orderby` 為 title 時，依標題排序
  - 回應包含符合條件的修訂版本總筆數（total）
  - 回應包含總頁數（total_pages = ceil(total / per_page)）
  - view context（預設）：每筆修訂版本回傳 id、author、date、date_gmt、modified、modified_gmt、parent、slug、guid、title（rendered）、content（rendered）；不含 raw 欄位
  - edit context：每筆修訂版本回傳所有欄位，包含 title（raw + rendered）、content（raw + rendered）
  - embed context：每筆修訂版本僅回傳精簡欄位（id、author、date、parent、slug、title rendered）
  - 區塊修訂版本不包含 excerpt 欄位

---

## Get Block Revision 領域服務

> 描述父層 `GetBlockRevision` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `requester_id`, `requester_role`, `parent_block_id`, `parent_block_author`, `revision_id`
- **Description**:
  - What: 系統驗證請求者是否具備取得指定區塊修訂版本的權限，並驗證父區塊與修訂版本的存在性及歸屬關係。
  - Why: 取得單一修訂版本需確認父區塊存在、修訂版本存在且歸屬正確、以及請求者具備對父區塊的編輯權限。
  - When: BlockRevisionsController 收到取得單一區塊修訂版本的請求並完成認證後，呼叫本服務驗證權限與存在性。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - 父區塊（`parent_block_id`）必須存在，否則操作失敗（block not found）
  - 修訂版本（`revision_id`）必須存在，否則操作失敗（revision not found）
  - 修訂版本的 parent 必須等於請求中的 `parent_block_id`，否則操作失敗（revision not found）
  - `requester_id` 必須為父區塊作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### FilterRevisionByContext
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `revision_data`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾修訂版本的回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍：view 回傳 rendered 欄位、edit 包含 raw 欄位、embed 僅回傳精簡欄位。
  - When: 系統需依照請求的 context 決定修訂版本回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 view、edit 或 embed 之一
- 後置（狀態）:
  - view context（預設）：回傳 id、author、date、date_gmt、modified、modified_gmt、parent、slug、guid、title（rendered）、content（rendered）；不含 raw 欄位
  - edit context：回傳所有欄位，包含 title（raw + rendered）、content（raw + rendered）、date_gmt、modified_gmt、guid
  - embed context：僅回傳精簡欄位（id、author、date、parent、slug、title rendered）；不含 content、date_gmt、modified_gmt、guid
  - 區塊修訂版本不包含 excerpt 欄位（任何 context 皆不回傳）

---

## Create Block Autosave 領域服務

> 描述父層 `CreateBlockAutosave` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckAutosavePermissions
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `requester_id`, `requester_role`, `parent_block_id`, `parent_block_author`
- **Description**:
  - What: 系統驗證請求者是否具備為指定區塊建立自動儲存的權限。權限基於父區塊的編輯權限。
  - Why: 自動儲存會影響區塊的暫存狀態，需確保僅有權編輯該區塊的用戶才能建立自動儲存。
  - When: BlockRevisionsController 收到建立區塊自動儲存的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - 父區塊（`parent_block_id`）必須存在，否則操作失敗（block not found）
  - `requester_id` 必須為父區塊作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### SaveAutosaveRevision
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `requester_id`, `parent_block_id`, `parent_block_status`, `parent_block_author`, `title`（可選）, `content`（可選）
- **Description**:
  - What: 系統為指定區塊建立或更新自動儲存修訂版本。採用雙路徑策略：若父區塊為草稿且請求者為作者，則直接更新父區塊本身；否則建立獨立的自動儲存修訂版本。每位用戶對每個區塊僅保留一份自動儲存，新的自動儲存會覆蓋舊的。自動儲存不影響已發布區塊的內容。不支援 excerpt 參數。
  - Why: 提供編輯過程中的暫存機制，讓用戶的編輯進度不會因意外中斷而遺失，同時確保已發布內容不受自動儲存影響。
  - When: 系統需為區塊建立自動儲存以暫存編輯中的變更。

##### Rules
- 前置（狀態）:
  - 父區塊必須存在
- 前置（參數）:
  - `title` 為可選
  - `content` 為可選
  - 不支援 excerpt 參數（區塊類型不支援摘要）
- 後置（狀態）:
  - 草稿路徑：當父區塊 status 為 draft 且 `requester_id` 為區塊作者時，直接更新父區塊本身（不建立修訂版本記錄）
  - 修訂版本路徑：其他情況下，建立獨立的自動儲存修訂版本
  - 若提交的內容與當前版本及既有自動儲存完全相同，不建立新記錄，回傳既有自動儲存
  - 若請求者已有自動儲存且內容不同，覆蓋既有的自動儲存記錄
  - 若請求者無既有自動儲存且內容不同，建立新的自動儲存修訂版本
  - 每位用戶對每個區塊僅保留一份自動儲存
  - 已發布區塊不會被自動儲存修改——自動儲存完全隔離為修訂版本
  - 回傳包含 title（rendered）、parent、content（rendered）等欄位

---

## Delete Block Revision 領域服務

> 描述父層 `DeleteBlockRevision` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeletePermissions
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `requester_id`, `requester_role`, `parent_block_id`, `parent_block_author`, `revision_id`
- **Description**:
  - What: 系統驗證請求者是否具備刪除指定區塊修訂版本的權限，並驗證父區塊與修訂版本的存在性及歸屬關係。同時檢查 force 參數是否為 true（修訂版本不支援回收桶機制）。
  - Why: 刪除修訂版本為不可逆操作，需確保請求者具備對父區塊的刪除權限，且修訂版本確實歸屬於指定的父區塊。
  - When: BlockRevisionsController 收到刪除區塊修訂版本的請求並完成認證後，呼叫本服務驗證權限與存在性。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - 父區塊（`parent_block_id`）必須存在，否則操作失敗（block not found）
  - 修訂版本（`revision_id`）必須存在，否則操作失敗（revision not found）
  - 修訂版本的 parent 必須等於請求中的 `parent_block_id`，否則操作失敗（revision not found）
  - `requester_id` 必須為父區塊作者且 `requester_role` 為 Author 以上，或 `requester_role` 為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - `force` 必須為 true，否則操作失敗（revisions do not support trashing）
- 後置（狀態）:
  - 無

---

#### PermanentlyDeleteRevision
- **Actor**: BlockRevisionsController
- **Aggregate**: BlockRevision
- **參數**: `parent_block_id`, `revision_id`
- **Description**:
  - What: 系統永久刪除指定的區塊修訂版本記錄。修訂版本及其關聯的中繼資料一併移除。父區塊不受任何影響（內容、狀態均不變）。
  - Why: 提供清理不需要的歷史記錄的能力。修訂版本不支援回收桶機制，刪除即為永久移除。
  - When: 系統需永久刪除指定的區塊修訂版本。

##### Rules
- 前置（狀態）:
  - 修訂版本必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 指定的修訂版本記錄從資料庫中永久移除，無法復原
  - 修訂版本關聯的中繼資料一併刪除
  - 父區塊完全不受影響（內容、狀態、其他修訂版本均不變）
  - 刪除後以相同 ID 查詢該修訂版本，視為資源不存在
  - 回傳被刪除的修訂版本資訊，包含 id 與 parent 欄位

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckListPermissions + ApplyRevisionQueryFilters + BuildPaginatedRevisionResponse | `block-revisions-list-revisions.feature` | GET `/wp/v2/blocks/{parent}/revisions` |
| CheckGetPermissions + FilterRevisionByContext | `block-revisions-get-revision.feature` | GET `/wp/v2/blocks/{parent}/revisions/{id}` |
| CheckAutosavePermissions + SaveAutosaveRevision | `block-revisions-create-autosave.feature` | POST `/wp/v2/blocks/{parent}/autosaves` |
| CheckDeletePermissions + PermanentlyDeleteRevision | `block-revisions-delete-revision.feature` | DELETE `/wp/v2/blocks/{parent}/revisions/{id}` |
