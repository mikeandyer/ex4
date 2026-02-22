# Event Storming: Template Part Revisions Domain Services

> 本 ES 探索的是 Template Part Revisions 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/template-part-revisions/` 下各 `.feature` 檔案。

---

## Actors

- **TemplatePartRevisionsController** [系統]: Template Part Revisions REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### TemplatePartRevision
> 模板組件的修訂版本記錄。每筆記錄代表模板組件在某個時間點的快照，以 `parent` 關聯至父模板組件。修訂版本為不可變記錄，僅支援查詢與永久刪除，不支援回收桶機制。

| 屬性 | 說明 |
|------|------|
| `id` | 修訂版本的唯一識別碼（整數），由系統自動產生 |
| `parent` | 父模板組件的資料庫 ID，關聯至對應的模板組件記錄 |
| `author` | 建立此修訂版本的用戶 ID |
| `date` | 修訂版本建立時間（ISO 8601 格式） |
| `date_gmt` | 修訂版本建立時間（GMT，ISO 8601 格式） |
| `modified` | 修訂版本修改時間（ISO 8601 格式） |
| `modified_gmt` | 修訂版本修改時間（GMT，ISO 8601 格式） |
| `slug` | 修訂版本的 slug，通常為自動產生格式（如 `{parent_id}-revision-v1`） |
| `guid` | 修訂版本的全域唯一識別碼 |
| `title` | 修訂版本的標題（包含 `rendered` 和 `raw`） |
| `content` | 修訂版本的 block markup 內容（包含 `rendered` 和 `raw`） |

---

## List Template Part Revisions 領域服務

> 描述父層 `ListTemplatePartRevisions` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListRevisionPermissions
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢模板組件修訂版本列表的權限。僅 Administrator 可執行此操作。
  - Why: 模板組件修訂版本屬於佈景主題管理功能，需限制為具備 edit_theme_options 能力的角色。
  - When: TemplatePartRevisionsController 收到列出修訂版本的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveParentTemplatePart
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `parent_template_part_id`
- **Description**:
  - What: 系統解析父模板組件的識別碼（格式為 `{theme}//{slug}`），確認該模板組件存在，並取得其資料庫 ID 以用於查詢關聯的修訂版本。
  - Why: 修訂版本以父模板組件的資料庫 ID 進行關聯，必須先確認父模板組件存在且有對應的資料庫記錄，才能查詢其修訂版本。
  - When: 系統需確認父模板組件存在並取得其資料庫 ID。

##### Rules
- 前置（狀態）:
  - 父模板組件必須存在（資料庫或主題檔案），否則操作失敗（template part not found）
- 前置（參數）:
  - `parent_template_part_id` 為必填，格式為 `{theme}//{slug}`
- 後置（狀態）:
  - 若父模板組件僅存在於主題檔案（無資料庫記錄），視為無修訂版本，後續查詢回傳空陣列
  - 若父模板組件有資料庫記錄，回傳其資料庫 ID 供修訂版本查詢使用

---

#### BuildPaginatedRevisionList
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `parent_wp_id`, `page`, `per_page`, `offset`, `order`, `orderby`, `context`
- **Description**:
  - What: 系統查詢指定父模板組件的所有修訂版本，依排序規則排列，套用分頁參數，並根據 context 過濾每筆修訂版本的回應欄位。
  - Why: 修訂版本列表需支援分頁與排序，並依 context 決定回應欄位範圍，確保回傳資料符合呼叫端需求。
  - When: 系統需查詢並組裝模板組件修訂版本列表的分頁回應。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - 預設依 `date` 降序排列（最新的在前）
  - `per_page` 預設為 10，`page` 預設為 1
  - 回應應包含符合條件的修訂版本總筆數（total）
  - 回應應包含總頁數（total_pages = ceil(total / per_page)）
  - 若父模板組件無修訂版本，回傳空陣列
  - `view` context 回傳 rendered 欄位（`id`、`parent`、`author`、`date`、`date_gmt`、`modified`、`modified_gmt`、`slug`、`guid`、`title.rendered`、`content.rendered`）
  - `edit` context 回傳所有欄位，包含 `title.raw`、`content.raw`
  - `embed` context 僅回傳精簡欄位（`id`、`parent`、`author`、`date`）

---

## Get Template Part Revision 領域服務

> 描述父層 `GetTemplatePartRevision` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckGetRevisionPermissions
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備取得單一模板組件修訂版本的權限。僅 Administrator 可執行此操作。
  - Why: 與列表操作相同，需限制為 Administrator 角色。
  - When: TemplatePartRevisionsController 收到取得修訂版本的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveRevisionBelonging
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `parent_template_part_id`, `revision_id`
- **Description**:
  - What: 系統解析父模板組件、驗證修訂版本存在性，並確認修訂版本確實屬於指定的父模板組件。
  - Why: 必須確保修訂版本與父模板組件之間的歸屬關係正確，防止跨資源存取。
  - When: 系統需驗證修訂版本的存在性及其與父模板組件的歸屬關係。

##### Rules
- 前置（狀態）:
  - 父模板組件必須存在，否則操作失敗（template part not found）
  - 修訂版本必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須匹配父模板組件的資料庫 ID，否則操作失敗（revision not found）
- 前置（參數）:
  - `parent_template_part_id` 為必填
  - `revision_id` 為必填
- 後置（狀態）:
  - 無

---

#### FilterRevisionResponseByContext
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `revision_data`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾修訂版本的回應欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 提供 rendered 欄位，edit 提供完整含 raw 欄位，embed 僅提供精簡欄位。
  - When: 系統需依照請求的 context 決定修訂版本回應的欄位範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - `view` context 回傳 rendered 欄位（`id`、`parent`、`author`、`date`、`date_gmt`、`modified`、`modified_gmt`、`slug`、`guid`、`title.rendered`、`content.rendered`）
  - `edit` context 回傳所有欄位，包含 `title.raw`、`content.raw`
  - `embed` context 僅回傳精簡欄位（`id`、`parent`、`author`、`date`）

---

## Delete Template Part Revision 領域服務

> 描述父層 `DeleteTemplatePartRevision` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckDeleteRevisionPermissions
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備刪除模板組件修訂版本的權限。僅 Administrator 可執行此操作。
  - Why: 刪除修訂版本為不可逆操作，需限制為 Administrator 角色。
  - When: TemplatePartRevisionsController 收到刪除修訂版本的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateDeleteRevisionInput
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `parent_template_part_id`, `revision_id`, `force`
- **Description**:
  - What: 系統驗證刪除請求的輸入參數，包含父模板組件存在性、修訂版本存在性與歸屬關係，以及 `force` 參數。修訂版本不支援回收桶機制，必須帶 `force=true`。
  - Why: 修訂版本僅支援永久刪除，需在刪除前確認所有前置條件。
  - When: 系統需驗證刪除修訂版本請求的合法性。

##### Rules
- 前置（狀態）:
  - 父模板組件必須存在，否則操作失敗（template part not found）
  - 修訂版本必須存在，否則操作失敗（revision not found）
  - 修訂版本的 `parent` 必須匹配父模板組件的資料庫 ID，否則操作失敗（revision not found）
- 前置（參數）:
  - `force` 必須為 `true`，否則操作失敗（revisions do not support trashing）
- 後置（狀態）:
  - 無

---

#### ForceDeleteRevision
- **Actor**: TemplatePartRevisionsController
- **Aggregate**: TemplatePartRevision
- **參數**: `revision_id`
- **Description**:
  - What: 系統永久刪除指定的修訂版本記錄。刪除後回傳被刪除修訂版本的完整資訊。
  - Why: 提供清理不需要的歷史記錄的能力，永久移除修訂版本以釋放系統資源。
  - When: 系統需永久刪除指定的修訂版本記錄。

##### Rules
- 前置（狀態）:
  - 修訂版本必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 修訂版本從資料庫中永久移除，無法復原
  - 刪除後以相同 `revision_id` 查詢，視為資源不存在
  - 刪除修訂版本不影響父模板組件的狀態與內容
  - 父模板組件的修訂版本數量減少 1

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| ListTemplatePartRevisions | `template-part-revisions-list-revisions.feature` | GET `/wp/v2/template-parts/{parent}/revisions` |
| GetTemplatePartRevision | `template-part-revisions-get-revision.feature` | GET `/wp/v2/template-parts/{parent}/revisions/{id}` |
| DeleteTemplatePartRevision | `template-part-revisions-delete-revision.feature` | DELETE `/wp/v2/template-parts/{parent}/revisions/{id}` |
