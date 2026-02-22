# Event Storming: Widgets Domain Services

> 本 ES 探索的是 Widgets 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/widgets/` 下各 `.feature` 檔案。

---

## Actors

- **WidgetsController** [系統]: Widgets REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Widget
> 已部署的小工具實例，代表一個配置於特定側邊欄（sidebar）中的小工具。每個 Widget 基於某個 WidgetType（`id_base`），並擁有自己的 instance 設定與渲染結果。

| 屬性 | 說明 |
|------|------|
| `id` | 小工具唯一識別碼，格式為 `{id_base}-{number}`（如 `text-2`、`search-3`），由系統自動產生 |
| `id_base` | 所屬小工具類型識別碼（如 `text`、`calendar`、`search`），關聯至 WidgetType |
| `sidebar` | 所屬側邊欄 ID（如 `sidebar-1`、`sidebar-2`、`wp_inactive_widgets`） |
| `rendered` | 小工具渲染後的 HTML 內容 |
| `rendered_form` | 小工具設定表單 HTML（僅 edit context 可見） |
| `instance` | 小工具設定實例，包含 raw（原始設定物件）與 encoded（base64 編碼 + hash）格式 |

---

## Create Widget 領域服務

> 描述父層 `CreateWidget` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckCreateWidgetPermissions
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立小工具的權限。僅 Administrator 可建立小工具。
  - Why: 小工具管理屬於佈景主題選項的一部分，需限制為具備佈景主題管理能力的最高權限角色。
  - When: WidgetsController 收到建立小工具的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateWidgetInput
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `id_base`, `sidebar`
- **Description**:
  - What: 系統驗證建立小工具的必填參數，包含 `id_base`（小工具類型）與 `sidebar`（目標側邊欄）。
  - Why: 在實際建立小工具前確保所有必要參數已提供，避免建立無類型或無歸屬的小工具。
  - When: 系統需驗證建立小工具請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `id_base` 為必填，未提供時操作失敗（id_base is required）
  - `sidebar` 為必填，未提供時操作失敗（sidebar is required）
- 後置（狀態）:
  - 無

---

#### InsertWidgetRecord
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `id_base`, `sidebar`, `instance`（可選）
- **Description**:
  - What: 系統建立小工具記錄，自動產生唯一 ID（`{id_base}-{number}` 格式，數字從同類型小工具最大編號 +1 開始），將小工具加入指定的 sidebar，並處理 instance 設定（raw 格式直接設定）。
  - Why: 這是建立小工具流程的核心寫入步驟，將小工具持久化並建立與 sidebar 的對應關係。
  - When: 系統需將小工具資料持久化並部署至指定側邊欄。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `id` 由系統自動產生，格式為 `{id_base}-{number}`
  - 同類型小工具已存在時，數字編號從最大值 +1 開始（如已有 `text-2`，新建為 `text-3`）
  - 小工具被加入指定的 `sidebar`
  - `instance` 若提供，設定為指定的小工具設定值
  - `instance` 未提供時，使用預設設定
  - 回傳建立後的小工具完整資料（含 `id`、`id_base`、`sidebar`、`rendered`）

---

## Get Widget 領域服務

> 描述父層 `GetWidget` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetWidgetPermissions
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備取得單一小工具的權限。僅 Administrator 可存取。
  - Why: 小工具管理屬於佈景主題選項，需限制為 Administrator。
  - When: WidgetsController 收到取得單一小工具的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### FetchWidgetById
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `widget_id`, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統透過 ID 查找指定的小工具，並依 context 參數控制回應欄位範圍。edit context 額外回傳 instance 與 rendered_form。
  - Why: 讓控制器能回傳特定小工具的詳細設定與渲染結果。
  - When: 系統需取得指定 ID 的小工具資料。

##### Rules
- 前置（狀態）:
  - 指定的小工具（`widget_id`）必須存在，否則操作失敗（widget not found）
- 前置（參數）:
  - `widget_id` 為必填
  - `context` 若提供，必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `view` context 回傳欄位：`id`、`id_base`、`sidebar`、`rendered`
  - `edit` context 回傳完整欄位：`id`、`id_base`、`sidebar`、`rendered`、`rendered_form`、`instance`
  - `embed` context 僅回傳精簡欄位：`id`、`id_base`、`sidebar`

---

## List Widgets 領域服務

> 描述父層 `ListWidgets` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListWidgetsPermissions
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢小工具列表的權限。僅 Administrator 可存取。
  - Why: 小工具管理屬於佈景主題選項，需限制為 Administrator。
  - When: WidgetsController 收到列出小工具的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### FetchAllWidgets
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `sidebar`（可選）, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統取得所有已部署的小工具列表。可透過 `sidebar` 參數篩選指定側邊欄的小工具。無分頁機制，一次回傳所有符合條件的結果。依 context 參數控制回應欄位範圍。
  - Why: 讓控制器能回傳系統中已部署的小工具清單，供管理介面管理各側邊欄中的小工具。
  - When: 系統需取得所有已部署小工具的清單。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `sidebar` 若提供，僅回傳該側邊欄中的小工具
  - `context` 若提供，必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 不支援分頁，一律回傳所有符合條件的小工具
  - 若指定 `sidebar`，結果僅包含該側邊欄中的小工具
  - `wp_inactive_widgets` 被視為一般側邊欄，可作為篩選目標
  - 若無符合條件的小工具，回傳空陣列
  - `view` context 回傳欄位：`id`、`id_base`、`sidebar`、`rendered`
  - `edit` context 回傳完整欄位：`id`、`id_base`、`sidebar`、`rendered`、`instance`
  - `embed` context 僅回傳精簡欄位：`id`、`id_base`、`sidebar`

---

## Update Widget 領域服務

> 描述父層 `UpdateWidget` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckUpdateWidgetPermissions
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `requester_id`, `requester_role`, `widget_id`
- **Description**:
  - What: 系統驗證請求者是否具備更新指定小工具的權限。僅 Administrator 可更新小工具。同時驗證小工具是否存在。
  - Why: 小工具管理屬於佈景主題選項，需限制為 Administrator。
  - When: WidgetsController 收到更新小工具的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 指定的小工具（`widget_id`）必須存在，否則操作失敗（widget not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ApplyWidgetUpdate
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `widget_id`, `sidebar`（可選）, `instance`（可選）
- **Description**:
  - What: 系統對小工具執行更新。支援 instance 修改（更新小工具設定）與 sidebar 重新指派（移動小工具到不同側邊欄，包含 `wp_inactive_widgets` 停用區）。可同時執行兩者。
  - Why: 讓管理者能調整小工具的內容設定與位置。sidebar 重新指派使小工具可在不同側邊欄間移動或被停用。
  - When: 系統需更新小工具的設定或移動小工具至不同側邊欄。

##### Rules
- 前置（狀態）:
  - 小工具必須存在（`widget_id` 對應的小工具記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 若提供 `sidebar`，小工具從當前側邊欄移至指定的新側邊欄
  - 若提供 `sidebar` 為 `wp_inactive_widgets`，小工具移至停用區
  - 若提供 `instance`，小工具的設定更新為指定值
  - 可同時提供 `sidebar` 與 `instance`，同時執行移動與設定更新
  - 回傳更新後的小工具完整資料（含 `id`、`sidebar`、`rendered`）

---

## Delete Widget 領域服務

> 描述父層 `DeleteWidget` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service（DeactivateWidget、ForceDeleteWidget）。

### Commands

#### DeactivateWidget
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `widget_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統將小工具從當前側邊欄移至停用區（`wp_inactive_widgets`）。小工具的 instance 設定保留不刪除。此為預設的刪除行為（`force=false` 或未指定 `force`）。
  - Why: 提供「軟刪除」機制，讓小工具不會被立即永久移除，允許管理者在停用區中重新啟用或永久刪除。
  - When: 系統需將小工具停用（軟刪除）。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 指定的小工具（`widget_id`）必須存在，否則操作失敗（widget not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 小工具的 `sidebar` 變更為 `wp_inactive_widgets`
  - 小工具的 instance 設定保留不刪除
  - 回傳小工具物件，`sidebar` 為 `wp_inactive_widgets`

---

#### ForceDeleteWidget
- **Actor**: WidgetsController
- **Aggregate**: Widget
- **參數**: `widget_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統永久刪除小工具。從所有側邊欄中移除小工具，並刪除小工具的 instance 資料。此為 `force=true` 時的行為。
  - Why: 提供永久移除小工具的能力，徹底清除小工具及其設定資料。
  - When: 系統需永久刪除小工具及其所有設定。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 指定的小工具（`widget_id`）必須存在，否則操作失敗（widget not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 小工具從所有側邊欄中永久移除
  - 小工具的 instance 資料一併刪除
  - 刪除後以相同 ID 查詢，視為資源不存在
  - 回傳 `deleted: true` 與被刪除小工具的資料快照

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckCreateWidgetPermissions | `widgets-create-widget.feature` | POST `/wp/v2/widgets` |
| ValidateCreateWidgetInput | `widgets-create-widget.feature` | POST `/wp/v2/widgets` |
| InsertWidgetRecord | `widgets-create-widget.feature` | POST `/wp/v2/widgets` |
| CheckGetWidgetPermissions | `widgets-get-widget.feature` | GET `/wp/v2/widgets/{id}` |
| FetchWidgetById | `widgets-get-widget.feature` | GET `/wp/v2/widgets/{id}` |
| CheckListWidgetsPermissions | `widgets-list-widgets.feature` | GET `/wp/v2/widgets` |
| FetchAllWidgets | `widgets-list-widgets.feature` | GET `/wp/v2/widgets` |
| CheckUpdateWidgetPermissions | `widgets-update-widget.feature` | PUT/PATCH `/wp/v2/widgets/{id}` |
| ApplyWidgetUpdate | `widgets-update-widget.feature` | PUT/PATCH `/wp/v2/widgets/{id}` |
| DeactivateWidget | `widgets-delete-widget.feature` | DELETE `/wp/v2/widgets/{id}` |
| ForceDeleteWidget | `widgets-delete-widget.feature` | DELETE `/wp/v2/widgets/{id}` (force=true) |
