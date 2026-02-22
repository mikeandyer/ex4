# Event Storming: Navigation Revisions Domain Services

> 本 ES 探索的是 Navigation Revisions 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/navigation-revisions/` 下各 `.feature` 檔案。

---

## Actors

- **NavigationRevisionsController** [系統]: Navigation Revisions REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### NavigationRevision
> 導航修訂版本記錄，代表某個導航在特定時間點的內容快照。每筆修訂版本隸屬於一個父導航，用於追蹤導航的歷史變更。自動儲存（autosave）為特殊類型的修訂版本，每位用戶對同一導航僅保留一份。

| 屬性 | 說明 |
|------|------|
| `id` | 修訂版本唯一識別碼，由系統自動產生 |
| `author` | 建立此修訂版本的用戶 ID |
| `date` | 建立時間（本地時間，ISO 8601 格式） |
| `date_gmt` | 建立時間（GMT，ISO 8601 格式） |
| `modified` | 最後修改時間（本地時間，ISO 8601 格式） |
| `modified_gmt` | 最後修改時間（GMT，ISO 8601 格式） |
| `parent` | 父導航 ID，指向原始導航記錄 |
| `slug` | 修訂版本的 URL 友善名稱 |
| `guid` | 全域唯一識別碼 |
| `title` | 修訂版本的標題（物件格式，含 rendered / raw） |
| `content` | 區塊標記語言內容（物件格式，含 rendered / raw） |

---

## Create Autosave 領域服務

> 描述父層 `CreateNavigationAutosave` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckAutosavePermissions
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`
- **Description**:
  - What: 系統驗證請求者是否具備為指定導航建立自動儲存的權限。需已認證且具備父導航的編輯權限（Editor 以上）。
  - Why: 導航為佈景主題層級資源，僅 Editor 以上角色可編輯導航內容，需在實際寫入前確認權限。
  - When: NavigationRevisionsController 收到建立自動儲存的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - 父導航（`parent_id`）必須存在，否則操作失敗（navigation not found）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - `parent_id` 為必填
- 後置（狀態）:
  - 無

---

#### CreateOrOverwriteAutosave
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `requester_id`, `parent_id`, `title`（可選）, `content`（可選）
- **Description**:
  - What: 系統為指定導航建立自動儲存修訂版本，儲存導航的暫存變更。若該用戶已有先前的自動儲存，新的自動儲存會覆蓋舊的。自動儲存不影響父導航的已發布內容。
  - Why: 讓編輯者能在編輯過程中暫存導航變更，而不影響前台已發布的導航內容，提供安全的編輯體驗。
  - When: 系統需為導航建立或覆蓋自動儲存修訂版本。

##### Rules
- 前置（狀態）:
  - 父導航必須存在
- 前置（參數）:
  - `title` 為選填，提供時儲存修改後的標題
  - `content` 為選填，提供時儲存修改後的區塊標記語言內容
- 後置（狀態）:
  - 建立一筆自動儲存類型的修訂版本記錄，`parent` 指向原始導航 ID
  - 同一用戶對同一導航的新自動儲存會覆蓋先前的自動儲存（每位用戶僅保留一份）
  - 自動儲存不影響父導航的已發布內容（標題、內容、狀態均不變）
  - `author` 設為建立自動儲存的用戶 ID

---

## List Revisions 領域服務

> 描述父層 `ListNavigationRevisions` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListRevisionsPermissions
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`
- **Description**:
  - What: 系統驗證請求者是否具備查詢指定導航修訂版本列表的權限。需已認證且具備父導航的編輯權限（Editor 以上）。
  - Why: 修訂版本包含導航的歷史變更資料，僅具備編輯權限的角色可查閱。
  - When: NavigationRevisionsController 收到列表修訂版本的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 父導航（`parent_id`）必須存在，否則操作失敗（navigation not found）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - `parent_id` 為必填
- 後置（狀態）:
  - 無

---

#### ApplyRevisionQueryFilters
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `parent_id`, `orderby`, `order`
- **Description**:
  - What: 系統對指定導航的修訂版本集合套用查詢條件，包含排序方式（date / id）與排序方向（asc / desc）。
  - Why: 列表查詢需支援多種排序方式，以便編輯者依需求瀏覽修訂版本歷史。
  - When: 系統需對修訂版本集合套用排序條件。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 預設依日期降序排列（最新的在前）
  - 指定 `orderby` 為 date 時，依建立日期排序
  - 指定 `orderby` 為 id 時，依修訂版本 ID 排序
  - 指定 `order` 為 asc 時，升序排列
  - 指定 `order` 為 desc 時，降序排列
  - 無修訂版本時，回傳空列表

---

#### BuildPaginatedRevisionResponse
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `revisionIds`, `page`, `per_page`, `offset`, `context`
- **Description**:
  - What: 系統對修訂版本集合執行分頁，並依 context（view / edit / embed）對每筆修訂版本的回應欄位進行過濾。
  - Why: 修訂版本列表需支援分頁機制，並根據不同 context 回傳不同欄位範圍。
  - When: 系統需對修訂版本集合進行分頁組裝，並依 context 過濾回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - 回應應包含符合條件的修訂版本總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - view context（預設）：每筆修訂版本回傳 rendered 欄位（title rendered、content rendered），含 date_gmt、modified、modified_gmt、guid
  - edit context：每筆修訂版本額外回傳 raw 欄位（title raw、content raw）
  - embed context：每筆修訂版本僅回傳精簡欄位（id、author、date、parent、slug、title rendered）

---

## Get Revision 領域服務

> 描述父層 `GetNavigationRevision` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetRevisionPermissions
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`, `revision_id`
- **Description**:
  - What: 系統驗證請求者是否具備取得指定導航修訂版本的權限，並驗證父導航與修訂版本的存在性及歸屬關係。
  - Why: 確保請求者具備編輯權限，且修訂版本確實隸屬於指定的父導航，避免跨導航存取。
  - When: NavigationRevisionsController 收到取得單一修訂版本的請求後，呼叫本服務驗證權限與存在性。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 父導航（`parent_id`）必須存在，否則操作失敗（navigation not found）
  - 修訂版本（`revision_id`）必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須與指定的 `parent_id` 匹配，否則操作失敗（revision not found）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - `parent_id` 為必填
  - `revision_id` 為必填
- 後置（狀態）:
  - 無

---

#### FilterRevisionResponseByContext
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `revisionData`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾修訂版本的回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 回傳 rendered 欄位，edit 額外提供 raw 欄位，embed 僅回傳精簡欄位。
  - When: 系統需依照請求的 context 決定修訂版本回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 view、edit 或 embed 之一
- 後置（狀態）:
  - view context（預設）：回傳 id、author、date、date_gmt、modified、modified_gmt、parent、slug、guid、title（rendered）、content（rendered）
  - edit context：回傳所有 view 欄位，title 與 content 額外含 raw 欄位
  - embed context：僅回傳精簡欄位 — id、author、date、parent、slug、title（rendered）
  - embed context 不包含：date_gmt、modified、modified_gmt、guid、content

---

## Delete Revision 領域服務

> 描述父層 `DeleteNavigationRevision` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeleteRevisionPermissions
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`, `revision_id`, `force`
- **Description**:
  - What: 系統驗證請求者是否具備刪除指定導航修訂版本的權限，並驗證父導航與修訂版本的存在性、歸屬關係，以及 force 參數。
  - Why: 修訂版本不支援回收桶機制，必須帶 force=true 才能執行永久刪除。需確保請求者具備相應權限且資源存在。
  - When: NavigationRevisionsController 收到刪除修訂版本的請求後，呼叫本服務驗證權限與參數。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 父導航（`parent_id`）必須存在，否則操作失敗（navigation not found）
  - 修訂版本（`revision_id`）必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須與指定的 `parent_id` 匹配，否則操作失敗（revision not found）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - `force` 必須為 true，否則操作失敗（revisions do not support trashing）
- 後置（狀態）:
  - 無

---

#### ForceDeleteRevision
- **Actor**: NavigationRevisionsController
- **Aggregate**: NavigationRevision
- **參數**: `parent_id`, `revision_id`
- **Description**:
  - What: 系統永久從資料庫中移除指定的導航修訂版本。刪除修訂版本不影響父導航的內容與狀態。
  - Why: 讓編輯者能清理不需要的歷史記錄，釋放系統資源。修訂版本不支援回收桶，僅支援永久刪除。
  - When: 系統需永久刪除導航修訂版本。

##### Rules
- 前置（狀態）:
  - 修訂版本必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 修訂版本記錄從資料庫中永久移除，無法復原
  - 刪除後以相同 `revision_id` 查詢，視為資源不存在
  - 父導航的內容、狀態、其他修訂版本均不受影響
  - 回傳被刪除修訂版本的 id 與 parent 資訊
