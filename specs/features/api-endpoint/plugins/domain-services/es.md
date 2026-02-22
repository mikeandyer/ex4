# Event Storming: Plugins Domain Services

> 本 ES 探索的是 Plugins 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/plugins/` 下各 `.feature` 檔案。

---

## Actors

- **PluginsController** [系統]: Plugins REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Plugin

> 外掛記錄，代表一個已安裝於系統中的外掛套件。外掛包含中繼資訊（名稱、版本、作者等）以及運行狀態。外掛的安裝來源為外部套件庫（如 WordPress.org）。

| 屬性 | 說明 |
|------|------|
| `plugin` | 外掛識別碼（格式為 `{directory}/{file}`，如 `akismet/akismet`），由安裝過程決定，為唯一識別符 |
| `name` | 外掛顯示名稱（唯讀，由外掛自身定義） |
| `status` | 外掛狀態：`active`（已啟用）或 `inactive`（已停用） |
| `version` | 外掛版本號（唯讀，由外掛自身定義） |
| `description` | 外掛描述，包含 `rendered`（HTML）與 `raw`（純文字）格式 |
| `author` | 外掛作者名稱（唯讀） |
| `author_uri` | 外掛作者網站 URL（唯讀） |
| `plugin_uri` | 外掛官方網站 URL（唯讀） |
| `requires_wp` | 最低系統版本需求（唯讀） |
| `requires_php` | 最低 PHP 版本需求（唯讀） |
| `network_only` | 是否僅限多站台網路啟用（唯讀） |
| `textdomain` | 國際化文字域（唯讀） |

---

## Install Plugin 領域服務

> 描述父層 `InstallPlugin` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckInstallPermissions
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備安裝外掛的權限。僅 Administrator 角色可執行安裝操作。
  - Why: 外掛安裝涉及系統層級的檔案操作與功能擴展，必須嚴格限制為最高權限角色，避免未授權的系統變更。
  - When: PluginsController 收到安裝外掛的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateInstallInput
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `slug`, `status`（可選）
- **Description**:
  - What: 系統驗證安裝外掛的輸入參數，包含 slug 必填性、外掛是否已存在於系統中、slug 是否可在外部套件庫中找到、以及 status 枚舉值的有效性。
  - Why: 在實際下載安裝前確保所有輸入合法，避免重複安裝已存在的外掛或安裝不存在的外掛。
  - When: 系統需驗證安裝外掛請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 系統中不得已存在相同 slug 的外掛，否則操作失敗（plugin already installed）
- 前置（參數）:
  - `slug` 為必填，未提供時操作失敗（slug is required）
  - `slug` 必須在外部套件庫中存在，不存在時操作失敗（plugin not found on wordpress.org）
  - `status` 若提供，必須為 `active` 或 `inactive`，其他值操作失敗（invalid plugin status）
- 後置（狀態）:
  - 無

---

#### InstallPluginFromRegistry
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `slug`, `status`（可選，預設 `inactive`）
- **Description**:
  - What: 系統從外部套件庫下載並安裝指定 slug 的外掛，安裝後根據 `status` 參數決定是否同時啟用。
  - Why: 這是安裝外掛流程的核心操作，將外掛檔案下載至系統並完成註冊，讓外掛可被管理與使用。
  - When: 系統需從外部套件庫安裝新外掛。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 新的 Plugin 記錄建立並可被系統識別
  - `plugin` 識別碼由安裝過程自動決定（格式為 `{directory}/{file}`）
  - 未指定 `status` 時，預設為 `inactive`
  - 指定 `status` 為 `active` 時，外掛安裝後自動啟用
  - 指定 `status` 為 `inactive` 時，外掛安裝後維持停用狀態
  - 安裝成功後回傳完整外掛資訊（`plugin`、`name`、`version`、`status`、`author` 等）

---

## Get Plugin 領域服務

> 描述父層 `GetPlugin` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckReadPermissions
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢外掛的權限。僅 Administrator 角色可查詢外掛資訊。
  - Why: 外掛資訊包含系統配置細節，需限制為 Administrator 存取以保護系統安全。
  - When: PluginsController 收到查詢外掛的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolvePluginAndFilterByContext
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `plugin_id`, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統查找指定識別碼的外掛，驗證其存在性，並根據 `context` 參數過濾回傳欄位。
  - Why: 不同 context 需要不同的欄位範圍；view 回傳基本資訊，edit 回傳含 raw 的完整資訊，embed 僅回傳精簡欄位。
  - When: 系統需取得特定外掛的資訊並依 context 過濾回傳欄位。

##### Rules
- 前置（狀態）:
  - 指定的外掛（`plugin_id`）必須存在於系統中，否則操作失敗（plugin not found）
- 前置（參數）:
  - `context` 若提供，必須為 `view`、`edit`、`embed` 之一
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `view` context 回傳欄位：`plugin`、`name`、`status`、`version`、`description`（rendered）、`author`、`author_uri`、`plugin_uri`、`requires_wp`、`requires_php`、`network_only`、`textdomain`
  - `edit` context 回傳所有欄位，`description` 包含 `rendered` 與 `raw`
  - `embed` context 僅回傳精簡欄位：`plugin`、`status`、`name`

---

## Update Plugin 領域服務

> 描述父層 `UpdatePlugin` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備更新（啟用/停用）外掛的權限。僅 Administrator 角色可執行更新操作。
  - Why: 外掛的啟用與停用影響系統運行行為，必須限制為 Administrator 角色以確保系統穩定性。
  - When: PluginsController 收到更新外掛的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateUpdateInput
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `plugin_id`, `status`
- **Description**:
  - What: 系統驗證更新外掛的輸入參數，包含外掛存在性與 status 枚舉值的有效性。
  - Why: 確保目標外掛存在且 status 值合法，避免對不存在的外掛或使用無效狀態值進行操作。
  - When: 系統需驗證更新外掛請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 指定的外掛（`plugin_id`）必須存在於系統中，否則操作失敗（plugin not found）
- 前置（參數）:
  - `status` 必須為 `active` 或 `inactive`，其他值（含空值）操作失敗（invalid plugin status）
- 後置（狀態）:
  - 無

---

#### ApplyPluginStatusChange
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `plugin_id`, `status`
- **Description**:
  - What: 系統更新外掛的運行狀態（啟用或停用）。唯讀欄位（name、version、description 等）即使傳入也會被忽略。同狀態重複設定仍視為成功。
  - Why: 更新操作的主要目的是控制外掛的啟用/停用狀態，讓管理員能管理網站上的外掛運行。
  - When: 系統需變更外掛的啟用/停用狀態。

##### Rules
- 前置（狀態）:
  - 外掛必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 外掛的 `status` 更新為指定值
  - `inactive` -> `active`：外掛啟用
  - `active` -> `inactive`：外掛停用
  - 同狀態重複設定（如已 active 再設 active）：操作成功，無狀態變更
  - 唯讀欄位（`name`、`version`、`description`、`author` 等）不受影響，即使請求中包含也會被忽略
  - 回傳更新後的完整外掛資訊

---

## Delete Plugin 領域服務

> 描述父層 `DeletePlugin` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeletePermissions
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備刪除外掛的權限。僅 Administrator 角色可執行刪除操作。
  - Why: 外掛刪除會永久移除外掛檔案，需嚴格限制為 Administrator 角色以防止誤操作。
  - When: PluginsController 收到刪除外掛的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### DeletePluginFiles
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `plugin_id`
- **Description**:
  - What: 系統永久刪除指定外掛。外掛必須為 `inactive` 狀態才能刪除；刪除會移除外掛的所有檔案與記錄。
  - Why: 提供永久移除不需要外掛的能力，清理系統資源並減少安全風險。刪除前必須先停用以防止移除正在運行的外掛導致系統異常。
  - When: 系統需永久刪除外掛及其所有檔案。

##### Rules
- 前置（狀態）:
  - 指定的外掛（`plugin_id`）必須存在於系統中，否則操作失敗（plugin not found）
  - 外掛的 `status` 必須為 `inactive`，若為 `active` 則操作失敗（plugin must be deactivated before deleting）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 外掛從系統中永久移除，無法復原
  - 刪除後以相同 `plugin_id` 查詢，視為資源不存在
  - 刪除不影響系統中的其他外掛
  - 回傳被刪除外掛的資訊，含 `deleted: true` 標記

---

## List Plugins 領域服務

> 描述父層 `ListPlugins` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢外掛列表的權限。僅 Administrator 角色可查詢外掛列表。
  - Why: 外掛列表包含系統配置資訊，需限制為 Administrator 存取以保護系統安全。
  - When: PluginsController 收到查詢外掛列表的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### BuildPluginListResponse
- **Actor**: PluginsController
- **Aggregate**: Plugin
- **參數**: `status`（可選）, `search`（可選）, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統取得所有已安裝外掛，依 `status` 與 `search` 進行篩選，並根據 `context` 過濾每個外掛的回傳欄位。不支援分頁，一次回傳所有符合條件的外掛。
  - Why: 提供管理員查看與管理所有已安裝外掛的能力，支援依狀態與關鍵字縮小查詢範圍。
  - When: 系統需回傳外掛列表查詢結果。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `status` 若提供，必須為 `active` 或 `inactive`
  - `context` 若提供，必須為 `view`、`edit`、`embed` 之一
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 不支援分頁，一律回傳所有符合條件的外掛
  - 若無已安裝外掛或無符合條件的外掛，回傳空陣列
  - 指定 `status` 時，結果僅包含該狀態的外掛
  - 指定 `search` 時，依關鍵字搜尋外掛名稱
  - `view` context 回傳基本欄位（`plugin`、`name`、`status`、`version`、`description` rendered、`author` 等）
  - `edit` context 回傳所有欄位，`description` 包含 `rendered` 與 `raw`
  - `embed` context 僅回傳精簡欄位（`plugin`、`status`、`name`）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckInstallPermissions, ValidateInstallInput, InstallPluginFromRegistry | `plugins-create-plugin.feature` | POST `/wp/v2/plugins` |
| CheckReadPermissions, ResolvePluginAndFilterByContext | `plugins-get-plugin.feature` | GET `/wp/v2/plugins/{plugin}` |
| CheckUpdatePermissions, ValidateUpdateInput, ApplyPluginStatusChange | `plugins-update-plugin.feature` | POST/PUT/PATCH `/wp/v2/plugins/{plugin}` |
| CheckDeletePermissions, DeletePluginFiles | `plugins-delete-plugin.feature` | DELETE `/wp/v2/plugins/{plugin}` |
| CheckListPermissions, BuildPluginListResponse | `plugins-list-plugins.feature` | GET `/wp/v2/plugins` |
