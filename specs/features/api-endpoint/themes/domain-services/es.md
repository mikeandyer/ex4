# Event Storming: Themes Domain Services

> 本 ES 探索的是 Themes 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/themes/` 下各 `.feature` 檔案。

---

## Actors

- **ThemesController** [系統]: Themes REST API 控制器（唯讀端點）。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。此控制器僅提供 List 與 Get 操作，不支援建立、更新或刪除。

---

## Aggregates

### Theme
> 佈景主題記錄，代表系統中已安裝的佈景主題。佈景主題為唯讀資源，不可透過 API 建立、更新或刪除。每個佈景主題以 `stylesheet` 作為唯一識別碼。

| 屬性 | 說明 |
|------|------|
| `stylesheet` | 佈景主題的唯一識別碼（stylesheet 名稱） |
| `template` | 父佈景主題的 stylesheet（子佈景主題適用）；非子佈景主題時等於自身的 `stylesheet` |
| `name` | 佈景主題名稱（包含 `rendered`；edit context 額外包含 `raw`） |
| `status` | 佈景主題狀態：`active`（啟用中）或 `inactive`（未啟用） |
| `is_block_theme` | 是否為區塊佈景主題 |
| `version` | 佈景主題版本號 |
| `requires_wp` | 最低系統版本需求 |
| `requires_php` | 最低 PHP 版本需求 |
| `screenshot` | 佈景主題截圖 URL |
| `author` | 佈景主題作者資訊（包含 `rendered`；edit context 額外包含 `raw`） |
| `description` | 佈景主題描述（包含 `rendered`；edit context 額外包含 `raw`） |
| `tags` | 佈景主題標籤（包含 `rendered`；edit context 額外包含 `raw`） |
| `theme_supports` | 佈景主題支援的功能（僅對 active 佈景主題有效） |
| `stylesheet_uri` | stylesheet 目錄 URI |
| `template_uri` | template 目錄 URI |

---

## List Themes 領域服務

> 描述父層 `ListThemes` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: ThemesController
- **Aggregate**: Theme
- **參數**: `requester_id`, `requester_role`, `requested_status`（可選）
- **Description**:
  - What: 系統驗證請求者的認證狀態與角色，並根據 `requested_status` 參數判定是否有權限執行查詢。所有認證用戶可查看 active 佈景主題；篩選 inactive 佈景主題需 Administrator 角色。
  - Why: 佈景主題列表的可見範圍依角色而異，需在查詢前確認權限，避免洩漏未授權的佈景主題資訊。
  - When: ThemesController 收到列表查詢請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
- 前置（參數）:
  - 若 `requested_status` 為 `inactive`，`requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### ResolveListVisibility
- **Actor**: ThemesController
- **Aggregate**: Theme
- **參數**: `requester_role`, `requested_status`（可選）
- **Description**:
  - What: 系統根據請求者的角色與 `requested_status` 參數，決定回傳的佈景主題範圍。非 Administrator 用戶僅可見 active 佈景主題；Administrator 不帶 status 時回傳所有佈景主題。
  - Why: 不同角色對佈景主題列表有不同的可見範圍，需在查詢時正確篩選。
  - When: 系統需決定某用戶在列表查詢中可見的佈景主題範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `requested_status` 為可選，接受 `active` 或 `inactive`
- 後置（狀態）:
  - 非 Administrator 用戶：不論 `requested_status` 為何，僅回傳 active 佈景主題
  - Administrator 不帶 `requested_status`：回傳所有佈景主題（active + inactive）
  - Administrator 帶 `requested_status=active`：僅回傳 active 佈景主題
  - Administrator 帶 `requested_status=inactive`：僅回傳 inactive 佈景主題
  - 不支援分頁，一律回傳完整列表

---

#### FilterListResponseByContext
- **Actor**: ThemesController
- **Aggregate**: Theme
- **參數**: `themes_data`, `context`
- **Description**:
  - What: 系統對列表中每個佈景主題，依 context（view / edit / embed）過濾回應欄位。
  - Why: 不同 context 需要不同的欄位範圍，view 提供 rendered 欄位，edit 額外包含 raw 值，embed 僅提供精簡欄位。
  - When: 系統需依照請求的 context 決定列表中各佈景主題的欄位範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - `view` context 回傳完整欄位：`stylesheet`、`template`、`name.rendered`、`status`、`is_block_theme`、`version`、`requires_wp`、`requires_php`、`screenshot`、`author.rendered`、`description.rendered`、`tags.rendered`、`theme_supports`、`stylesheet_uri`、`template_uri`
  - `edit` context 回傳所有欄位，`name`、`description`、`author`、`tags` 包含 `rendered` 與 `raw`
  - `embed` context 僅回傳精簡欄位（`stylesheet`、`template`、`name`），不包含 `description`、`author`、`version`、`theme_supports` 等
  - `theme_supports` 僅對 active 佈景主題回傳實際值；inactive 佈景主題不回傳此欄位的實際值

---

## Get Theme 領域服務

> 描述父層 `GetTheme` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: ThemesController
- **Aggregate**: Theme
- **參數**: `requester_id`, `requester_role`, `theme_status`
- **Description**:
  - What: 系統驗證請求者是否具備取得指定佈景主題的權限。所有認證用戶可查看 active 佈景主題；查看 inactive 佈景主題需 Administrator 角色。
  - Why: inactive 佈景主題的資訊應僅對管理員可見，需依佈景主題的 active/inactive 狀態判定權限。
  - When: ThemesController 收到取得佈景主題的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
- 前置（參數）:
  - 若 `theme_status` 為 `inactive`，`requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 若 `theme_status` 為 `active`，任何已認證用戶皆可存取（Subscriber 以上）
- 後置（狀態）:
  - 無

---

#### ResolveTheme
- **Actor**: ThemesController
- **Aggregate**: Theme
- **參數**: `stylesheet`
- **Description**:
  - What: 系統根據 `stylesheet` 識別碼查詢佈景主題，確認其存在並取得完整資訊。
  - Why: 需確認佈景主題存在於系統中，並取得其所有屬性供後續處理。
  - When: 系統需取得指定佈景主題的完整資料。

##### Rules
- 前置（狀態）:
  - 佈景主題必須存在（已安裝於系統中），否則操作失敗（theme not found）
- 前置（參數）:
  - `stylesheet` 為必填，不可為空字串，空字串視為不存在（theme not found）
- 後置（狀態）:
  - 回傳佈景主題的完整資料
  - 判定佈景主題的 `status`（active 或 inactive）
  - 判定是否為子佈景主題（`stylesheet` 與 `template` 不同時為子佈景主題）

---

#### FilterThemeResponseByContext
- **Actor**: ThemesController
- **Aggregate**: Theme
- **參數**: `theme_data`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾佈景主題的回應欄位。
  - Why: 不同使用情境需要不同的欄位範圍。view 提供 rendered 欄位，edit 額外提供 raw 值，embed 僅提供精簡欄位。
  - When: 系統需依照請求的 context 決定佈景主題回應的欄位範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - `view` context 回傳完整欄位：`stylesheet`、`template`、`name.rendered`、`status`、`is_block_theme`、`version`、`requires_wp`、`requires_php`、`screenshot`、`author.rendered`、`description.rendered`、`tags.rendered`、`theme_supports`、`stylesheet_uri`、`template_uri`
  - `edit` context 回傳所有欄位，`name`、`description`、`author`、`tags` 包含 `rendered` 與 `raw`
  - `embed` context 僅回傳精簡欄位（`stylesheet`、`template`、`name`），不包含 `description`、`author`、`version`、`theme_supports` 等
  - `theme_supports` 僅對 active 佈景主題回傳實際功能支援資訊
  - 子佈景主題的 `template` 欄位指向父佈景主題的 stylesheet
  - 非子佈景主題的 `template` 等於自身的 `stylesheet`

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| ListThemes | `themes-list-themes.feature` | GET `/wp/v2/themes` |
| GetTheme | `themes-get-theme.feature` | GET `/wp/v2/themes/{stylesheet}` |
