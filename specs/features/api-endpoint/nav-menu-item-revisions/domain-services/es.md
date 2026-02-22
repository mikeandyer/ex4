# Event Storming: Nav Menu Item Revisions Domain Services

> 本 ES 探索的是 Nav Menu Item Revisions 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/nav-menu-item-revisions/` 下各 `.feature` 檔案。

---

## Actors

- **NavMenuItemRevisionsController** [系統]: Nav Menu Item Revisions REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。管理選單項目的修訂版本與自動儲存操作。

---

## Aggregates

### NavMenuItemRevision
> 選單項目的修訂版本記錄，持久化於資料庫中。每筆記錄代表選單項目在某個時間點的內容快照，用於追蹤歷史變更或暫存自動儲存。

| 屬性 | 說明 |
|------|------|
| `id` | 修訂版本的唯一識別碼，由系統自動產生 |
| `author` | 建立修訂版本的用戶 ID |
| `date` | 建立時間（ISO 8601 格式，本地時間） |
| `date_gmt` | 建立時間（ISO 8601 格式，GMT 時間） |
| `modified` | 最後修改時間（ISO 8601 格式，本地時間） |
| `modified_gmt` | 最後修改時間（ISO 8601 格式，GMT 時間） |
| `parent` | 父選單項目 ID，關聯至原始的選單項目記錄 |
| `slug` | 修訂版本的 slug |
| `guid` | 全域唯一識別碼 |
| `title` | 修訂版本的標題（含 rendered / raw） |

---

## Create Autosave 領域服務

> 描述父層 `CreateAutosave` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckAutosavePermissions
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`
- **Description**:
  - What: 系統驗證請求者是否具備為選單項目建立自動儲存的權限，並確認父選單項目存在。僅 Administrator 角色可執行此操作。
  - Why: 自動儲存會建立修訂版本記錄，需確保請求者具備佈景主題管理能力，且操作對象的選單項目存在。
  - When: NavMenuItemRevisionsController 收到建立自動儲存的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 父選單項目（`parent_id`）必須存在，否則操作失敗（menu item not found）
- 前置（參數）:
  - `parent_id` 為必填
- 後置（狀態）:
  - 無

---

#### SaveAutosaveRevision
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `requester_id`, `parent_id`, `title`（選填）, `url`（選填）
- **Description**:
  - What: 系統為指定的選單項目建立自動儲存修訂版本，儲存暫存的變更內容（如修改後的標題或 URL）。同一用戶對同一選單項目的新自動儲存會覆蓋先前的自動儲存。
  - Why: 提供編輯過程中的暫存機制，讓用戶在提交變更前能保存工作進度，且不影響已發布的選單項目內容。
  - When: 系統需為選單項目建立或更新自動儲存修訂版本。

##### Rules
- 前置（狀態）:
  - 父選單項目（`parent_id`）必須存在
- 前置（參數）:
  - `title` 為選填，修改後的標題
  - `url` 為選填，修改後的 URL
- 後置（狀態）:
  - 新的自動儲存修訂版本建立並持久化
  - 若同一用戶已有先前的自動儲存，新的自動儲存覆蓋舊的自動儲存
  - 修訂版本的 `parent` 欄位指向原始選單項目 ID
  - `author` 設為當前請求者的用戶 ID
  - `date` 設為當前時間

---

#### VerifyAutosaveIsolation
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `parent_id`
- **Description**:
  - What: 系統確保自動儲存操作不影響父選單項目的已發布內容。自動儲存僅修改修訂版本記錄，父選單項目的標題、URL 等欄位保持不變。
  - Why: 自動儲存是暫存機制，不應改變已發布內容的狀態，確保用戶在尚未明確提交前，已發布的選單維持一致。
  - When: 系統需確認自動儲存後父選單項目的內容未被影響。

##### Rules
- 前置（狀態）:
  - 父選單項目（`parent_id`）必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 父選單項目的所有欄位（title、url、status 等）保持不變
  - 自動儲存的變更僅存在於修訂版本記錄中

---

## List Revisions 領域服務

> 描述父層 `ListRevisions` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListRevisionsPermissions
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`
- **Description**:
  - What: 系統驗證請求者是否具備查詢選單項目修訂版本列表的權限，並確認父選單項目存在。僅 Administrator 角色可執行此操作。
  - Why: 修訂版本列表涉及佈景主題配置的歷史資料，需限制為具備佈景主題管理能力的角色。
  - When: NavMenuItemRevisionsController 收到列表修訂版本的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 父選單項目（`parent_id`）必須存在，否則操作失敗（menu item not found）
- 前置（參數）:
  - `parent_id` 為必填
- 後置（狀態）:
  - 無

---

#### ApplyRevisionQueryFilters
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `parent_id`, `page`, `per_page`
- **Description**:
  - What: 系統對指定選單項目的修訂版本集合進行查詢，套用分頁參數，並驗證分頁參數的合法性。
  - Why: 修訂版本列表需支援分頁機制，避免一次回傳過多資料。
  - When: 系統需對修訂版本集合套用分頁查詢條件。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - 無狀態變更（唯讀操作）

---

#### BuildPaginatedRevisionList
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `parent_id`, `page`, `per_page`
- **Description**:
  - What: 系統對指定選單項目的修訂版本進行排序（預設依日期降序）與分頁，組裝為包含總筆數與總頁數的回應。
  - Why: 修訂版本列表需依照時間順序呈現歷史記錄，並提供分頁導覽資訊。
  - When: 系統需組裝修訂版本的分頁回應。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 預設依日期降序排列（最新的在前）
  - `per_page` 預設為 10
  - `page` 預設為 1
  - 若選單項目無修訂版本，回傳空陣列
  - 回應包含符合條件的修訂版本總筆數
  - 回應包含總頁數（= ceil(total / per_page)）

---

## Get Revision 領域服務

> 描述父層 `GetRevision` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetRevisionPermissions
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`, `revision_id`
- **Description**:
  - What: 系統驗證請求者的權限，並確認父選單項目存在、修訂版本存在、且修訂版本歸屬正確（三重所有權驗證）。
  - Why: 需確保修訂版本確實屬於指定的父選單項目，避免透過路徑操作存取不屬於該父項目的修訂版本。
  - When: NavMenuItemRevisionsController 收到取得單一修訂版本的請求並完成認證後，呼叫本服務驗證權限與存在性。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 父選單項目（`parent_id`）必須存在，否則操作失敗（menu item not found）
  - 修訂版本（`revision_id`）必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須與指定的父選單項目匹配，否則操作失敗（revision not found）
- 前置（參數）:
  - `parent_id` 為必填
  - `revision_id` 為必填
- 後置（狀態）:
  - 無

---

#### ResolveRevision
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `parent_id`, `revision_id`
- **Description**:
  - What: 系統取得指定的修訂版本詳細資訊，包含完整欄位（id、author、date、date_gmt、modified、modified_gmt、parent、slug、guid、title）。
  - Why: 讓控制器能回傳修訂版本在某個時間點的完整內容快照。
  - When: 系統需取得指定修訂版本的詳細資訊。

##### Rules
- 前置（狀態）:
  - 修訂版本必須存在且歸屬正確
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳欄位：`id`、`author`、`date`、`date_gmt`、`modified`、`modified_gmt`、`parent`、`slug`、`guid`、`title`

---

## Delete Revision 領域服務

> 描述父層 `DeleteRevision` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckDeleteRevisionPermissions
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`, `revision_id`
- **Description**:
  - What: 系統驗證請求者的權限，並確認父選單項目存在、修訂版本存在、且修訂版本歸屬正確（三重所有權驗證）。
  - Why: 刪除是不可逆操作，需確保權限合法且操作對象正確。
  - When: NavMenuItemRevisionsController 收到刪除修訂版本的請求並完成認證後，呼叫本服務驗證權限與存在性。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 父選單項目（`parent_id`）必須存在，否則操作失敗（menu item not found）
  - 修訂版本（`revision_id`）必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須與指定的父選單項目匹配，否則操作失敗（revision not found）
- 前置（參數）:
  - `parent_id` 為必填
  - `revision_id` 為必填
- 後置（狀態）:
  - 無

---

#### ValidateForceDelete
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `force`
- **Description**:
  - What: 系統驗證刪除請求是否帶有 `force=true` 參數。修訂版本不支援回收桶機制，必須強制永久刪除。
  - Why: 修訂版本無回收桶概念，為防止意外操作，要求明確指定 force=true 才能執行刪除。
  - When: 系統需驗證刪除修訂版本的 force 參數。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `force` 必須為 true，否則操作失敗（revisions do not support trashing）
- 後置（狀態）:
  - 無

---

#### PermanentlyDeleteRevision
- **Actor**: NavMenuItemRevisionsController
- **Aggregate**: NavMenuItemRevision
- **參數**: `parent_id`, `revision_id`
- **Description**:
  - What: 系統永久刪除指定的修訂版本記錄。刪除後該修訂版本無法復原。刪除修訂版本不影響父選單項目的狀態。
  - Why: 讓管理者能清理不需要的歷史記錄，釋放系統資源。
  - When: 系統需永久移除指定的修訂版本。

##### Rules
- 前置（狀態）:
  - 修訂版本必須存在且歸屬正確
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 修訂版本記錄從資料庫中永久移除，無法復原
  - 刪除後以相同 `revision_id` 查詢，視為資源不存在
  - 父選單項目的所有欄位（title、url、status 等）保持不變
  - 父選單項目的修訂版本數量減少 1

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckAutosavePermissions + SaveAutosaveRevision + VerifyAutosaveIsolation | `nav-menu-item-revisions-create-autosave.feature` | POST `/wp/v2/menu-items/{parent_id}/autosaves` |
| CheckListRevisionsPermissions + ApplyRevisionQueryFilters + BuildPaginatedRevisionList | `nav-menu-item-revisions-list-revisions.feature` | GET `/wp/v2/menu-items/{parent_id}/revisions` |
| CheckGetRevisionPermissions + ResolveRevision | `nav-menu-item-revisions-get-revision.feature` | GET `/wp/v2/menu-items/{parent_id}/revisions/{revision_id}` |
| CheckDeleteRevisionPermissions + ValidateForceDelete + PermanentlyDeleteRevision | `nav-menu-item-revisions-delete-revision.feature` | DELETE `/wp/v2/menu-items/{parent_id}/revisions/{revision_id}` |
