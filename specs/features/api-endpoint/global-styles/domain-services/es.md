# Event Storming: Global Styles Domain Services

> 本 ES 探索的是 Global Styles 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/global-styles/` 下各 `.feature` 檔案。

---

## Actors

- **GlobalStylesController** [系統]: Global Styles REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。僅提供 Get 與 Update 操作（無 Create / Delete / List）。

---

## Aggregates

### GlobalStyles

> 全域樣式記錄，以 JSON 格式儲存網站的佈景主題樣式（styles）與設定（settings）。系統中通常只有一筆活動的全域樣式記錄。每次更新時系統自動建立修訂版本。

| 屬性 | 說明 |
|------|------|
| `id` | 全域樣式的唯一識別碼（唯讀） |
| `title` | 全域樣式標題（含 raw 與 rendered） |
| `styles` | 樣式配置物件（nullable），包含 color、typography、css 等樣式設定 |
| `settings` | 設定配置物件（nullable），包含 color、typography 等功能開關設定 |

---

## Get Global Styles 領域服務

> 描述父層 `GetGlobalStyles` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: GlobalStylesController
- **Aggregate**: GlobalStyles
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備取得全域樣式的權限。需為已認證用戶且角色為 Administrator。
  - Why: 全域樣式屬於佈景主題管理範疇，僅 Administrator 具備存取權限。所有非 Administrator 角色（含 Editor、Author、Contributor、Subscriber）皆不可存取。
  - When: GlobalStylesController 收到取得全域樣式的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveGlobalStylesAccess
- **Actor**: GlobalStylesController
- **Aggregate**: GlobalStyles
- **參數**: `global_styles_id`, `context`
- **Description**:
  - What: 系統驗證全域樣式存在，從儲存的 JSON 內容中解析 `styles` 與 `settings`，根據 `context` 參數（view / edit）組裝回應。
  - Why: 需確保資源存在，並依 context 決定回應的欄位範圍。
  - When: 系統需取得指定全域樣式的完整資料。

##### Rules
- 前置（狀態）:
  - `global_styles_id` 對應的全域樣式必須存在，否則操作失敗（global styles not found）
- 前置（參數）:
  - `context` 若提供，必須為 `view` 或 `edit`；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳欄位：`id`、`title`、`styles`、`settings`
  - `view` context 回傳基本欄位
  - `edit` context 回傳完整欄位（含 `title` 的 raw 值）

---

## Update Global Styles 領域服務

> 描述父層 `UpdateGlobalStyles` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: GlobalStylesController
- **Aggregate**: GlobalStyles
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備更新全域樣式的權限。需為已認證用戶且角色為 Administrator。
  - Why: 全域樣式的更新屬於佈景主題管理操作，僅 Administrator 具備此權限。所有非 Administrator 角色皆不可更新。
  - When: GlobalStylesController 收到更新全域樣式的請求並完成認證後，呼叫本服務。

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
- **Actor**: GlobalStylesController
- **Aggregate**: GlobalStyles
- **參數**: `global_styles_id`, `styles`, `settings`
- **Description**:
  - What: 系統驗證更新全域樣式的輸入參數。全域樣式必須存在，且提供的 `styles` 與 `settings` 須為合法物件。
  - Why: 確保資源存在性與輸入資料的合法性，避免無效資料寫入系統。
  - When: 系統需驗證更新全域樣式請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - `global_styles_id` 對應的全域樣式必須存在，否則操作失敗（global styles not found）
- 前置（參數）:
  - `styles` 為選填，nullable 物件
  - `settings` 為選填，nullable 物件
- 後置（狀態）:
  - 無

---

#### ApplyGlobalStylesUpdate
- **Actor**: GlobalStylesController
- **Aggregate**: GlobalStyles
- **參數**: `global_styles_id`, `styles`, `settings`
- **Description**:
  - What: 系統將新的 `styles` 和 `settings` 合併至現有全域樣式配置。可僅更新 `styles`、僅更新 `settings`、或同時更新兩者。更新後自動建立修訂版本，並清除相關佈景主題快取。
  - Why: 實現全域樣式的部分更新，新值與現有配置合併而非完全覆蓋，確保未變更的部分保持不變。修訂版本提供歷史追蹤能力。
  - When: 系統需對全域樣式的 styles 與 settings 執行更新。

##### Rules
- 前置（狀態）:
  - 全域樣式必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 提供 `styles` 時，新 styles 與現有 styles 合併
  - 提供 `settings` 時，新 settings 與現有 settings 合併
  - 可同時提供 `styles` 與 `settings`，兩者皆合併
  - 系統自動建立一筆修訂版本（revision），記錄更新後的 styles 與 settings 快照
  - 相關佈景主題快取被清除
  - 回傳更新後的完整全域樣式物件，包含 `id`、`title`、`styles`、`settings`

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckGetPermissions, ResolveGlobalStylesAccess | `global-styles-get-global-styles.feature` | GET `/wp/v2/global-styles/{id}` |
| CheckUpdatePermissions, ValidateUpdateInput, ApplyGlobalStylesUpdate | `global-styles-update-global-styles.feature` | PUT/PATCH `/wp/v2/global-styles/{id}` |
