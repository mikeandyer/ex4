# Event Storming: Global Styles Revisions Domain Services

> 本 ES 探索的是 Global Styles Revisions 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/global-styles-revisions/` 下各 `.feature` 檔案。

---

## Actors

- **GlobalStylesRevisionsController** [系統]: Global Styles Revisions REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。此控制器為唯讀端點，僅提供 List 與 Get 操作。

---

## Aggregates

### GlobalStylesRevision

> 全域樣式修訂版本記錄。每次更新全域樣式時系統自動建立一筆修訂版本，保存當時的 styles 與 settings 快照。修訂版本為唯讀資源，不可被建立、更新或刪除。

| 屬性 | 說明 |
|------|------|
| `id` | 修訂版本的唯一識別碼，由系統自動產生 |
| `parent` | 父全域樣式的 ID |
| `author` | 建立此修訂版本的用戶 ID |
| `date` | 修訂版本的建立時間（本地時間，ISO 8601 格式） |
| `date_gmt` | 修訂版本的建立時間（GMT，ISO 8601 格式） |
| `modified` | 最後修改本地時間（ISO 8601 格式） |
| `modified_gmt` | 最後修改 GMT 時間（ISO 8601 格式） |
| `settings` | 該修訂版本的設定配置快照（物件） |
| `styles` | 該修訂版本的樣式配置快照（物件） |

---

## Get Revision 領域服務

> 描述父層 `GetGlobalStylesRevision` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetRevisionPermissions
- **Actor**: GlobalStylesRevisionsController
- **Aggregate**: GlobalStylesRevision
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備取得全域樣式修訂版本的權限。需為已認證用戶且角色為 Administrator。
  - Why: 全域樣式修訂版本屬於佈景主題管理範疇，僅 Administrator 具備存取權限。
  - When: GlobalStylesRevisionsController 收到取得單一修訂版本的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveRevisionAccess
- **Actor**: GlobalStylesRevisionsController
- **Aggregate**: GlobalStylesRevision
- **參數**: `parent_id`, `revision_id`, `context`
- **Description**:
  - What: 系統驗證父全域樣式存在、修訂版本存在、且修訂版本確實屬於指定的父全域樣式。根據 `context` 參數（view / edit / embed）過濾回應欄位。
  - Why: 需確保父子關係正確，並依 context 決定回應的欄位可見範圍。
  - When: 系統需取得指定修訂版本的完整資料。

##### Rules
- 前置（狀態）:
  - `parent_id` 對應的父全域樣式必須存在，否則操作失敗（global styles not found）
  - `revision_id` 對應的修訂版本必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須匹配 `parent_id`
- 前置（參數）:
  - `context` 若提供，必須為 `view`、`edit`、`embed` 其中之一；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `view` / `edit` context 回傳完整欄位：`id`、`parent`、`author`、`date`、`date_gmt`、`modified`、`modified_gmt`、`settings`、`styles`
  - `embed` context 僅回傳精簡欄位：`id`、`author`、`date`

---

## List Revisions 領域服務

> 描述父層 `ListGlobalStylesRevisions` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListRevisionsPermissions
- **Actor**: GlobalStylesRevisionsController
- **Aggregate**: GlobalStylesRevision
- **參數**: `requester_id`, `requester_role`, `parent_id`
- **Description**:
  - What: 系統驗證請求者是否具備列出全域樣式修訂版本的權限，並驗證父全域樣式存在。需為已認證用戶且角色為 Administrator。
  - Why: 全域樣式修訂版本屬於佈景主題管理範疇，僅 Administrator 具備存取權限。同時必須確保父資源存在。
  - When: GlobalStylesRevisionsController 收到查詢修訂版本列表的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - `parent_id` 對應的父全域樣式必須存在，否則操作失敗（global styles not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### BuildRevisionListResponse
- **Actor**: GlobalStylesRevisionsController
- **Aggregate**: GlobalStylesRevision
- **參數**: `parent_id`, `page`, `per_page`, `offset`
- **Description**:
  - What: 系統查詢指定父全域樣式下的所有修訂版本，依日期與 ID 降序排列，套用分頁參數，組裝回應。每筆修訂版本包含當時的 `styles` 與 `settings` 快照。
  - Why: 修訂版本列表需支援分頁，預設依日期降序排列以便查看最新的變更。
  - When: 系統需查詢全域樣式修訂版本列表並組裝分頁回應。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 預設依日期與 ID 降序排列
  - 若無修訂版本，回傳空陣列
  - `per_page` 預設為 10
  - `page` 預設為 1
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - 每筆修訂版本包含 `id`、`parent`、`author`、`date`、`settings`、`styles` 欄位
  - 每筆修訂版本的 `styles` 與 `settings` 為該修訂版本建立時的快照
  - 回應包含符合條件的修訂版本總筆數
  - 回應包含總頁數（= ceil(total / per_page)）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckGetRevisionPermissions, ResolveRevisionAccess | `global-styles-revisions-get-revision.feature` | GET `/wp/v2/global-styles/{parent}/revisions/{id}` |
| CheckListRevisionsPermissions, BuildRevisionListResponse | `global-styles-revisions-list-revisions.feature` | GET `/wp/v2/global-styles/{parent}/revisions` |
