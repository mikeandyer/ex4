# Event Storming: Templates Domain Services

> 本 ES 探索的是 Templates 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/templates/` 下各 `.feature` 檔案。

---

## Actors

- **TemplatesController** [系統]: Templates REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Template
> 範本記錄，代表網站頁面的整體佈局結構。範本可來自主題檔案或由用戶自訂建立於資料庫。資料庫記錄優先於主題檔案。每個範本以 `{theme}//{slug}` 作為唯一識別碼。

| 屬性 | 說明 |
|------|------|
| `id` | 範本的唯一識別碼，格式為 `{theme}//{slug}` |
| `theme` | 關聯的佈景主題 slug |
| `slug` | 範本的 slug，在同一主題下唯一 |
| `type` | 固定為 `wp_template` |
| `source` | 來源，`theme`（主題檔案）或 `custom`（資料庫自訂） |
| `origin` | 原始來源（若為主題覆蓋，origin 為 `theme`） |
| `title` | 範本標題（包含 `rendered` 和 `raw`） |
| `content` | block markup 內容（包含 `rendered`、`raw`、`block_version`） |
| `description` | 範本描述 |
| `status` | 範本狀態（`publish`、`draft`、`trash` 等），預設為 `publish` |
| `wp_id` | 資料庫中的 post ID（主題範本的 wp_id 為 0） |
| `has_theme_file` | 是否有對應的主題檔案 |
| `is_custom` | 是否為用戶自訂建立 |
| `author` | 建立者的用戶 ID（主題範本的 author 為 0） |
| `modified` | 最後修改時間（ISO 8601 格式） |

---

## Create Template 領域服務

> 描述父層 `CreateTemplate` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立範本的權限。僅 Administrator 可執行此操作。
  - Why: 範本屬於佈景主題管理功能，需限制為具備 edit_theme_options 能力的角色。
  - When: TemplatesController 收到建立範本的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateInput
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `slug`, `title`（可選）, `content`（可選）, `description`（可選）, `status`（可選）
- **Description**:
  - What: 系統驗證建立範本的所有輸入參數，包含必填欄位檢查與唯一性檢查。
  - Why: 在實際寫入資料庫前確保所有輸入合法，避免產生不一致的資料狀態。
  - When: 系統需驗證建立範本請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 系統中不得存在相同 `{theme}//{slug}` 的範本，否則操作失敗（template already exists）
- 前置（參數）:
  - `slug` 為必填，不可為空字串，否則操作失敗（slug is required）
- 後置（狀態）:
  - 無

---

#### InsertTemplateRecord
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `requester_id`, `slug`, `title`（可選）, `content`（可選）, `description`（可選）, `status`（可選）
- **Description**:
  - What: 系統建立範本記錄，設定 type 為 `wp_template`，ID 格式為 `{theme}//{slug}`，並套用預設值。
  - Why: 這是建立範本流程的核心寫入步驟，將參數持久化至資料庫。
  - When: 系統需將範本資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `id` 格式為 `{theme}//{slug}`，其中 `theme` 為當前啟用佈景主題的 slug
  - `type` 固定為 `wp_template`
  - `source` 設為 `custom`
  - `is_custom` 設為 `true`
  - `has_theme_file` 設為 `false`
  - `status` 未指定時預設為 `publish`
  - `author` 設為 `requester_id`
  - `wp_id` 設為資料庫產生的 post ID
  - `content` 未指定時為空
  - `title` 未指定時為空
  - `description` 未指定時為空

---

## Get Template 領域服務

> 描述父層 `GetTemplate` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備取得範本的權限。僅 Administrator 可執行此操作。
  - Why: 範本屬於佈景主題管理功能，需限制為具備 edit_theme_options 能力的角色。
  - When: TemplatesController 收到取得範本的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveTemplate
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `template_id`
- **Description**:
  - What: 系統解析範本的識別碼（格式為 `{theme}//{slug}`），先從資料庫查詢是否有自訂版本，若無再查詢主題檔案。兩者皆無則視為不存在。
  - Why: 範本可來自資料庫或主題檔案，資料庫優先。需按照來源優先順序解析。
  - When: 系統需取得指定範本的完整資料。

##### Rules
- 前置（狀態）:
  - 範本必須存在（資料庫或主題檔案），否則操作失敗（template not found）
- 前置（參數）:
  - `template_id` 為必填，格式為 `{theme}//{slug}`
- 後置（狀態）:
  - 回傳範本的完整資料，包含 `id`、`slug`、`theme`、`type`、`source`、`origin`、`title`、`content`、`description`、`status`、`wp_id`、`has_theme_file`、`is_custom`、`author`、`modified`

---

#### FilterTemplateResponseByContext
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `template_data`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾範本的回應欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 提供 rendered 欄位，edit 提供含 raw 欄位，embed 僅提供精簡欄位。
  - When: 系統需依照請求的 context 決定範本回應的欄位範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - `view` context 回傳標準欄位，`title` 與 `content` 包含 `rendered`
  - `edit` context 回傳所有欄位，`title` 與 `content` 包含 `rendered` 與 `raw`
  - `embed` context 僅回傳精簡欄位（`id`、`slug`、`theme`、`type`），不包含 `content`

---

## List Templates 領域服務

> 描述父層 `ListTemplates` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢範本列表的權限。僅 Administrator 可執行此操作。
  - Why: 範本列表屬於佈景主題管理功能，需限制為 Administrator 角色。
  - When: TemplatesController 收到列表查詢請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### MergeAndFilterTemplates
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `wp_id`（可選）, `area`（可選）, `post_type`（可選）, `context`
- **Description**:
  - What: 系統合併資料庫與主題檔案系統中的範本，去除重複（資料庫記錄優先於同 slug 的主題檔案），並依 `wp_id`、`area`、`post_type` 等參數篩選結果。
  - Why: 範本來自資料庫與主題檔案兩種來源，需合併後去重，確保列表完整且無重複。
  - When: 系統需取得合併後的範本列表。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `wp_id` 為可選，提供時僅回傳指定資料庫 ID 的範本
  - `area` 為可選，提供時僅回傳該區域的範本
  - `post_type` 為可選，提供時僅回傳適用於該文章類型的範本
- 後置（狀態）:
  - 列表包含所有來源的範本（資料庫 + 主題檔案），不重複
  - 資料庫記錄覆蓋同 slug 的主題檔案記錄
  - 若指定篩選條件但無符合結果，回傳空陣列
  - 每個範本包含 `source` 欄位標明來源

---

#### FilterListResponseByContext
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `templates_data`, `context`
- **Description**:
  - What: 系統對列表中每個範本，依 context（view / edit / embed）過濾回應欄位。
  - Why: 列表中每個範本的欄位可見度依 context 決定，與取得單一範本一致。
  - When: 系統需依照請求的 context 決定列表中各範本的欄位範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - `view` context 回傳標準欄位，`title` 與 `content` 包含 `rendered`
  - `edit` context 回傳所有欄位，`title` 與 `content` 包含 `rendered` 與 `raw`
  - `embed` context 僅回傳精簡欄位（`id`、`slug`、`theme`、`type`）

---

## Update Template 領域服務

> 描述父層 `UpdateTemplate` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備更新範本的權限。僅 Administrator 可執行此操作。
  - Why: 範本更新屬於佈景主題管理功能，需限制為 Administrator 角色。
  - When: TemplatesController 收到更新範本的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateUpdateExistence
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `template_id`
- **Description**:
  - What: 系統驗證目標範本是否存在。若範本不存在，操作失敗。
  - Why: 更新操作必須針對已存在的範本，需先確認其存在性。
  - When: 系統需驗證更新目標的存在性。

##### Rules
- 前置（狀態）:
  - 範本必須存在（資料庫或主題檔案），否則操作失敗（template not found）
- 前置（參數）:
  - `template_id` 為必填，格式為 `{theme}//{slug}`
- 後置（狀態）:
  - 無

---

#### ApplyTemplateUpdate
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `template_id`, `title`（可選）, `content`（可選）, `description`（可選）, `status`（可選）
- **Description**:
  - What: 系統對範本執行部分更新，僅更新請求中提供的欄位。若範本來源為主題檔案且無資料庫副本，自動建立資料庫副本後再更新。更新後 `modified` 時間戳自動更新。
  - Why: 實現部分更新語義，讓用戶只需傳入要變更的欄位。主題範本首次更新時需自動建立資料庫副本以保留主題原始版本。
  - When: 系統需對範本主體欄位執行更新。

##### Rules
- 前置（狀態）:
  - 範本必須存在
- 前置（參數）:
  - 所有欄位皆為可選
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 若提供 `title`，範本標題更新為新值
  - 若提供 `content`，範本內容更新為新值
  - 若提供 `description`，範本描述更新為新值
  - 若提供 `status`，範本狀態更新為新值（如 `publish`、`draft`）
  - `modified` 時間戳自動更新為當前時間
  - 若來源為主題檔案且無資料庫副本，系統自動建立資料庫副本後再更新
  - 更新後 `source` 變為 `custom`

---

## Delete Template 領域服務

> 描述父層 `DeleteTemplate` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service（TrashTemplate、ForceDeleteTemplate）。

### Commands

#### CheckDeletePermissions
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備刪除範本的權限。僅 Administrator 可執行此操作。
  - Why: 範本刪除屬於佈景主題管理功能，需限制為 Administrator 角色。
  - When: TemplatesController 收到刪除範本的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### TrashTemplate
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `template_id`
- **Description**:
  - What: 系統將範本移至回收桶。範本狀態變更為 TRASH。此為預設刪除行為（不帶 force 參數時）。
  - Why: 提供軟刪除機制，讓範本不會被立即永久移除，允許後續還原。
  - When: 系統需將範本移至回收桶（不帶 force=true 時的預設行為）。

##### Rules
- 前置（狀態）:
  - 範本必須存在，否則操作失敗（template not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 範本狀態變更為 TRASH
  - 回傳被刪除範本的資訊，包含 `id`、`slug` 等

---

#### ForceDeleteTemplate
- **Actor**: TemplatesController
- **Aggregate**: Template
- **參數**: `template_id`
- **Description**:
  - What: 系統永久刪除範本。自訂範本從資料庫永久移除；主題覆蓋範本刪除後恢復主題原始版本。
  - Why: 提供永久移除範本的能力，徹底清除自訂記錄或還原為主題預設。
  - When: 系統需永久刪除範本（帶 force=true 時）。

##### Rules
- 前置（狀態）:
  - 範本必須存在，否則操作失敗（template not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 自訂範本（source=custom，無主題檔案）：從資料庫永久移除，刪除後查詢視為不存在
  - 主題覆蓋範本（source=custom，有主題檔案）：刪除資料庫記錄，主題原始版本自動恢復
  - 回傳被刪除範本的完整資訊，`deleted` 欄位設為 `true`
  - 刪除後再以相同 `template_id` 查詢，若為自訂範本則視為不存在；若為主題覆蓋範本則回傳主題原始版本
  - 刪除不影響其他範本

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CreateTemplate | `templates-create-template.feature` | POST `/wp/v2/templates` |
| GetTemplate | `templates-get-template.feature` | GET `/wp/v2/templates/{id}` |
| ListTemplates | `templates-list-templates.feature` | GET `/wp/v2/templates` |
| UpdateTemplate | `templates-update-template.feature` | PUT/PATCH `/wp/v2/templates/{id}` |
| DeleteTemplate | `templates-delete-template.feature` | DELETE `/wp/v2/templates/{id}` |
