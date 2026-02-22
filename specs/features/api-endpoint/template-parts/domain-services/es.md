# Event Storming: Template Parts Domain Services

> 本 ES 探索的是 Template Parts 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/template-parts/` 下各 `.feature` 檔案。

---

## Actors

- **TemplatePartsController** [系統]: Template Parts REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### TemplatePart
> 模板組件記錄，代表網站的可重用區域（如 header、footer、sidebar）。模板組件可來自主題檔案或由用戶自訂建立於資料庫。資料庫記錄優先於主題檔案。每個模板組件以 `{theme}//{slug}` 作為唯一識別碼。

| 屬性 | 說明 |
|------|------|
| `id` | 模板組件的唯一識別碼，格式為 `{theme}//{slug}` |
| `theme` | 關聯的佈景主題 slug |
| `slug` | 模板組件的 slug，在同一主題下唯一 |
| `type` | 固定為 `wp_template_part` |
| `source` | 來源，`theme`（主題檔案）或 `custom`（資料庫自訂） |
| `origin` | 原始來源（若為主題覆蓋，origin 為 `theme`） |
| `title` | 模板組件標題（包含 `rendered` 和 `raw`） |
| `content` | block markup 內容（包含 `rendered`、`raw`、`block_version`） |
| `description` | 模板組件描述 |
| `status` | 模板組件狀態（`publish`、`draft`、`trash` 等），預設為 `publish` |
| `area` | 模板組件的區域歸屬（`header`、`footer`、`sidebar`、`uncategorized` 等） |
| `wp_id` | 資料庫中的 post ID（主題模板組件的 wp_id 為 0） |
| `has_theme_file` | 是否有對應的主題檔案 |
| `is_custom` | 是否為用戶自訂建立 |
| `author` | 建立者的用戶 ID（主題模板組件的 author 為 0） |
| `modified` | 最後修改時間（ISO 8601 格式） |

---

## Create Template Part 領域服務

> 描述父層 `CreateTemplatePart` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立模板組件的權限。僅 Administrator 可執行此操作。
  - Why: 模板組件屬於佈景主題管理功能，需限制為具備 edit_theme_options 能力的角色。
  - When: TemplatePartsController 收到建立模板組件的請求並完成認證後，呼叫本服務。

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
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `slug`, `area`, `title`（可選）, `content`（可選）, `description`（可選）, `status`（可選）
- **Description**:
  - What: 系統驗證建立模板組件的所有輸入參數，包含必填欄位檢查與唯一性檢查。
  - Why: 在實際寫入資料庫前確保所有輸入合法，避免產生不一致的資料狀態。
  - When: 系統需驗證建立模板組件請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 系統中不得存在相同 `{theme}//{slug}` 的模板組件，否則操作失敗（template part already exists）
- 前置（參數）:
  - `slug` 為必填，不可為空字串，否則操作失敗（slug is required）
  - `area` 為必填，否則操作失敗（area is required）
- 後置（狀態）:
  - 無

---

#### InsertTemplatePartRecord
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `requester_id`, `slug`, `area`, `title`（可選）, `content`（可選）, `description`（可選）, `status`（可選）
- **Description**:
  - What: 系統建立模板組件記錄，設定 type 為 `wp_template_part`，ID 格式為 `{theme}//{slug}`，設定區域歸屬，並套用預設值。
  - Why: 這是建立模板組件流程的核心寫入步驟，將參數持久化至資料庫。
  - When: 系統需將模板組件資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `id` 格式為 `{theme}//{slug}`，其中 `theme` 為當前啟用佈景主題的 slug
  - `type` 固定為 `wp_template_part`
  - `source` 設為 `custom`
  - `is_custom` 設為 `true`
  - `has_theme_file` 設為 `false`
  - `status` 未指定時預設為 `publish`
  - `author` 設為 `requester_id`
  - `area` 設為指定值（`header`、`footer`、`sidebar`、`uncategorized` 等）
  - `content` 未指定時為空
  - `title` 未指定時為空
  - `description` 未指定時為空

---

## Get Template Part 領域服務

> 描述父層 `GetTemplatePart` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備取得模板組件的權限。僅 Administrator 可執行此操作。
  - Why: 模板組件屬於佈景主題管理功能，需限制為具備 edit_theme_options 能力的角色。
  - When: TemplatePartsController 收到取得模板組件的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveTemplatePart
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `template_part_id`
- **Description**:
  - What: 系統解析模板組件的識別碼（格式為 `{theme}//{slug}`），先從資料庫查詢是否有自訂版本，若無再查詢主題檔案。兩者皆無則視為不存在。
  - Why: 模板組件可來自資料庫或主題檔案，資料庫優先。需按照來源優先順序解析。
  - When: 系統需取得指定模板組件的完整資料。

##### Rules
- 前置（狀態）:
  - 模板組件必須存在（資料庫或主題檔案），否則操作失敗（template part not found）
- 前置（參數）:
  - `template_part_id` 為必填，格式為 `{theme}//{slug}`
- 後置（狀態）:
  - 回傳模板組件的完整資料，包含 `id`、`slug`、`theme`、`type`、`source`、`origin`、`title`、`content`、`description`、`status`、`area`、`wp_id`、`has_theme_file`、`is_custom`、`author`、`modified`

---

#### FilterTemplatePartResponseByContext
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `template_part_data`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾模板組件的回應欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 提供 rendered 欄位，edit 提供含 raw 欄位，embed 僅提供精簡欄位。
  - When: 系統需依照請求的 context 決定模板組件回應的欄位範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - `view` context 回傳標準欄位，`title` 與 `content` 包含 `rendered`
  - `edit` context 回傳所有欄位，`title` 與 `content` 包含 `rendered` 與 `raw`
  - `embed` context 僅回傳精簡欄位（`id`、`slug`、`theme`、`area`），不包含 `content`

---

## List Template Parts 領域服務

> 描述父層 `ListTemplateParts` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢模板組件列表的權限。僅 Administrator 可執行此操作。
  - Why: 模板組件列表屬於佈景主題管理功能，需限制為 Administrator 角色。
  - When: TemplatePartsController 收到列表查詢請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### MergeAndFilterTemplateParts
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `area`（可選）, `context`
- **Description**:
  - What: 系統合併資料庫與主題檔案系統中的模板組件，去除重複（資料庫記錄優先於同 slug 的主題檔案），並依 `area` 參數篩選結果。
  - Why: 模板組件來自資料庫與主題檔案兩種來源，需合併後去重，確保列表完整且無重複。
  - When: 系統需取得合併後的模板組件列表。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `area` 為可選，提供時僅回傳該區域的模板組件
- 後置（狀態）:
  - 列表包含所有來源的模板組件（資料庫 + 主題檔案），不重複
  - 資料庫記錄覆蓋同 slug 的主題檔案記錄
  - 若指定 `area`，結果僅包含該區域的模板組件
  - 若無任何模板組件，回傳空陣列

---

#### FilterListResponseByContext
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `template_parts_data`, `context`
- **Description**:
  - What: 系統對列表中每個模板組件，依 context（view / edit / embed）過濾回應欄位。
  - Why: 列表中每個模板組件的欄位可見度依 context 決定，與取得單一模板組件一致。
  - When: 系統需依照請求的 context 決定列表中各模板組件的欄位範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - `view` context 回傳標準欄位，`title` 與 `content` 包含 `rendered`
  - `edit` context 回傳所有欄位，`title` 與 `content` 包含 `rendered` 與 `raw`
  - `embed` context 僅回傳精簡欄位（`id`、`slug`、`theme`、`area`）

---

## Update Template Part 領域服務

> 描述父層 `UpdateTemplatePart` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備更新模板組件的權限。僅 Administrator 可執行此操作。
  - Why: 模板組件更新屬於佈景主題管理功能，需限制為 Administrator 角色。
  - When: TemplatePartsController 收到更新模板組件的請求並完成認證後，呼叫本服務。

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
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `template_part_id`
- **Description**:
  - What: 系統驗證目標模板組件是否存在。若模板組件不存在，操作失敗。
  - Why: 更新操作必須針對已存在的模板組件，需先確認其存在性。
  - When: 系統需驗證更新目標的存在性。

##### Rules
- 前置（狀態）:
  - 模板組件必須存在（資料庫或主題檔案），否則操作失敗（template part not found）
- 前置（參數）:
  - `template_part_id` 為必填，格式為 `{theme}//{slug}`
- 後置（狀態）:
  - 無

---

#### ApplyTemplatePartUpdate
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `template_part_id`, `title`（可選）, `content`（可選）, `description`（可選）, `status`（可選）, `area`（可選）
- **Description**:
  - What: 系統對模板組件執行部分更新，僅更新請求中提供的欄位。若模板組件來源為主題檔案且無資料庫副本，自動建立資料庫副本後再更新。更新後 `modified` 時間戳自動更新。
  - Why: 實現部分更新語義，讓用戶只需傳入要變更的欄位。主題模板組件首次更新時需自動建立資料庫副本以保留主題原始版本。
  - When: 系統需對模板組件主體欄位執行更新。

##### Rules
- 前置（狀態）:
  - 模板組件必須存在
- 前置（參數）:
  - 所有欄位皆為可選
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 若提供 `title`，模板組件標題更新為新值
  - 若提供 `content`，模板組件內容更新為新值
  - 若提供 `description`，模板組件描述更新為新值
  - 若提供 `status`，模板組件狀態更新為新值（如 `publish`、`draft`）
  - 若提供 `area`，模板組件區域歸屬更新為新值
  - `modified` 時間戳自動更新為當前時間
  - 若來源為主題檔案且無資料庫副本，系統自動建立資料庫副本後再更新
  - 更新後 `source` 變為 `custom`

---

## Delete Template Part 領域服務

> 描述父層 `DeleteTemplatePart` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service（TrashTemplatePart、ForceDeleteTemplatePart）。

### Commands

#### CheckDeletePermissions
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備刪除模板組件的權限。僅 Administrator 可執行此操作。
  - Why: 模板組件刪除屬於佈景主題管理功能，需限制為 Administrator 角色。
  - When: TemplatePartsController 收到刪除模板組件的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### TrashTemplatePart
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `template_part_id`
- **Description**:
  - What: 系統將模板組件移至回收桶。模板組件狀態變更為 TRASH。此為預設刪除行為（不帶 force 參數時）。
  - Why: 提供軟刪除機制，讓模板組件不會被立即永久移除，允許後續還原。
  - When: 系統需將模板組件移至回收桶（不帶 force=true 時的預設行為）。

##### Rules
- 前置（狀態）:
  - 模板組件必須存在，否則操作失敗（template part not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 模板組件狀態變更為 TRASH
  - 回傳被刪除模板組件的資訊，status 為 `trash`

---

#### ForceDeleteTemplatePart
- **Actor**: TemplatePartsController
- **Aggregate**: TemplatePart
- **參數**: `template_part_id`
- **Description**:
  - What: 系統永久刪除模板組件。自訂模板組件從資料庫永久移除；主題覆蓋模板組件刪除後恢復主題原始版本。
  - Why: 提供永久移除模板組件的能力，徹底清除自訂記錄或還原為主題預設。
  - When: 系統需永久刪除模板組件（帶 force=true 時）。

##### Rules
- 前置（狀態）:
  - 模板組件必須存在，否則操作失敗（template part not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 自訂模板組件（source=custom，無主題檔案）：從資料庫永久移除，刪除後查詢視為不存在
  - 主題覆蓋模板組件（source=custom，有主題檔案）：刪除資料庫記錄，主題原始版本自動恢復
  - 刪除後回傳被刪除模板組件的完整資訊

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CreateTemplatePart | `template-parts-create-template-part.feature` | POST `/wp/v2/template-parts` |
| GetTemplatePart | `template-parts-get-template-part.feature` | GET `/wp/v2/template-parts/{id}` |
| ListTemplateParts | `template-parts-list-template-parts.feature` | GET `/wp/v2/template-parts` |
| UpdateTemplatePart | `template-parts-update-template-part.feature` | PUT/PATCH `/wp/v2/template-parts/{id}` |
| DeleteTemplatePart | `template-parts-delete-template-part.feature` | DELETE `/wp/v2/template-parts/{id}` |
