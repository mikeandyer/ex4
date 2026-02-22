# Event Storming: Font Families Domain Services

> 本 ES 探索的是 Font Families 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/font-families/` 下各 `.feature` 檔案。

---

## Actors

- **FontFamiliesController** [系統]: Font Families REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### FontFamily

> 字型家族記錄，代表一組字型的集合（如 Open Sans、Roboto），包含字型名稱、slug、CSS font-family 值等設定。每個字型家族可擁有多個子字型面（FontFace）。

| 屬性 | 說明 |
|------|------|
| `id` | 字型家族的唯一識別碼，由系統自動產生 |
| `theme_json_version` | Theme JSON 版本號（有效值為 2 或 3，預設 3） |
| `font_faces` | 子字型面列表（FontFace 記錄的陣列） |
| `font_family_settings` | 字型家族設定物件，包含以下子屬性 |
| `font_family_settings.name` | 字型家族顯示名稱（必填） |
| `font_family_settings.slug` | URL 友善的唯一識別名稱（必填，建立後不可變更） |
| `font_family_settings.fontFamily` | CSS font-family 值（必填） |
| `font_family_settings.preview` | 預覽圖片 URL（選填） |

---

## Create Font Family 領域服務

> 描述父層 `CreateFontFamily` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立字型家族的權限。需為已認證用戶且角色為 Administrator。
  - Why: 字型家族的管理屬於佈景主題管理操作，僅 Administrator 具備此權限，需在實際寫入前完成權限檢查。
  - When: FontFamiliesController 收到建立字型家族的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateInput
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `font_family_settings`, `theme_json_version`
- **Description**:
  - What: 系統驗證建立字型家族的輸入參數：`font_family_settings` 為必填 JSON 字串，其中 `name`、`slug`、`fontFamily` 皆為必填。同時驗證 `slug` 的唯一性。
  - Why: 確保必填欄位完整性，並避免 slug 碰撞導致資料不一致。
  - When: 系統需驗證建立字型家族請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 系統中不得已存在相同 `slug` 的字型家族，否則操作失敗（slug already exists）
- 前置（參數）:
  - `font_family_settings` 為必填，未提供時操作失敗（font_family_settings is required）
  - `font_family_settings.name` 為必填，缺少時操作失敗（name is required）
  - `font_family_settings.slug` 為必填，缺少時操作失敗（slug is required）
  - `font_family_settings.fontFamily` 為必填，缺少時操作失敗（fontFamily is required）
  - `font_family_settings.preview` 為選填
  - `theme_json_version` 為選填，有效值為 2 或 3
- 後置（狀態）:
  - 無

---

#### InsertFontFamilyRecord
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `font_family_settings`, `theme_json_version`
- **Description**:
  - What: 系統建立字型家族記錄，將 `name` 作為標題、`slug` 作為 URL 名稱、其餘 settings（fontFamily、preview）作為 JSON 內容持久化。`theme_json_version` 未指定時預設為 3。
  - Why: 這是建立字型家族流程的核心寫入步驟，將字型家族資料持久化至資料庫。
  - When: 系統需將字型家族資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 新的 FontFamily 記錄建立並持久化
  - `id` 由系統自動產生
  - `theme_json_version` 未指定時預設為 3
  - `font_faces` 初始為空陣列
  - `font_family_settings` 包含 `name`、`slug`、`fontFamily`，以及可選的 `preview`
  - 建立後可透過 ID 查詢到新建的字型家族

---

## Get Font Family 領域服務

> 描述父層 `GetFontFamily` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckReadPermissions
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備讀取字型家族的權限。需為已認證用戶且角色為 Contributor 以上。
  - Why: 字型家族的讀取需要基礎的 read 能力，Subscriber 不具備此權限。
  - When: FontFamiliesController 收到查詢字型家族的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveFontFamilyAccess
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `font_family_id`, `context`
- **Description**:
  - What: 系統驗證字型家族存在，並根據 `context` 參數（view / edit / embed）組裝回應，包含 `font_faces` 子資源列表。若無字型面，`font_faces` 為空陣列。
  - Why: 需確保資源存在，並依 context 決定回應的欄位範圍。
  - When: 系統需取得指定字型家族的完整資料。

##### Rules
- 前置（狀態）:
  - `font_family_id` 對應的字型家族必須存在，否則操作失敗（font family not found）
- 前置（參數）:
  - `context` 若提供，必須為 `view`、`edit`、`embed` 其中之一；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳欄位：`id`、`theme_json_version`、`font_faces`、`font_family_settings`（含 name、slug、fontFamily、preview）
  - `font_faces` 為該字型家族下所有子字型面的列表
  - 若無子字型面，`font_faces` 為空陣列

---

## Update Font Family 領域服務

> 描述父層 `UpdateFontFamily` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備更新字型家族的權限。需為已認證用戶且角色為 Administrator。
  - Why: 字型家族的更新屬於佈景主題管理操作，僅 Administrator 具備此權限。
  - When: FontFamiliesController 收到更新字型家族的請求並完成認證後，呼叫本服務。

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
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `font_family_id`, `font_family_settings`
- **Description**:
  - What: 系統驗證更新字型家族的輸入參數。字型家族必須存在，且 `slug` 為不可變更欄位——若請求中包含 `slug` 變更，操作失敗。
  - Why: 確保資源存在性，並保護 `slug` 的不可變更性。
  - When: 系統需驗證更新字型家族請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - `font_family_id` 對應的字型家族必須存在，否則操作失敗（font family not found）
- 前置（參數）:
  - `slug` 為不可變更欄位，若請求中嘗試變更 `slug`，操作失敗（slug is immutable）
- 後置（狀態）:
  - 無

---

#### ApplyFontFamilyUpdate
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `font_family_id`, `font_family_settings`
- **Description**:
  - What: 系統對字型家族執行部分更新。可更新的欄位為 `name`、`fontFamily`、`preview`。僅更新請求中提供的欄位，未提供的欄位保持不變。
  - Why: 實現 PATCH 語義，讓請求者只需傳入要變更的欄位。
  - When: 系統需對字型家族的設定欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 字型家族必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - `name` 若提供，字型家族名稱應更新為新值
  - `fontFamily` 若提供，CSS font-family 值應更新為新值
  - `preview` 若提供，預覽圖片 URL 應更新為新值
  - `slug` 永遠不變
  - 更新後可查詢確認新值

---

## Delete Font Family 領域服務

> 描述父層 `DeleteFontFamily` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeletePermissions
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `requester_id`, `requester_role`, `font_family_id`, `force`
- **Description**:
  - What: 系統驗證請求者是否具備刪除字型家族的權限。需為已認證用戶且角色為 Administrator。同時驗證字型家族存在，以及 `force` 參數必須為 true（字型家族不支援回收桶）。
  - Why: 字型家族的刪除屬於佈景主題管理操作，僅 Administrator 具備此權限。字型家族不支援軟刪除。
  - When: FontFamiliesController 收到刪除字型家族的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - `font_family_id` 對應的字型家族必須存在，否則操作失敗（font family not found）
- 前置（參數）:
  - `force` 必須為 true，否則操作失敗（font families do not support trashing）
- 後置（狀態）:
  - 無

---

#### ForceDeleteFontFamily
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `font_family_id`
- **Description**:
  - What: 系統永久刪除字型家族及其所有子字型面（連帶刪除）。移除字型家族本體、所有關聯的子字型面記錄及其中繼資料。刪除一個字型家族不影響其他字型家族。
  - Why: 字型家族不支援回收桶機制，所有刪除皆為永久刪除。連帶刪除確保不會產生孤兒子資源。
  - When: 系統需永久刪除字型家族及其所有關聯資料。

##### Rules
- 前置（狀態）:
  - 字型家族必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 字型家族記錄從資料庫中永久刪除，無法復原
  - 所有關聯的子字型面（FontFace）記錄一併永久刪除
  - 子字型面的相關中繼資料一併移除
  - 刪除後以相同 ID 查詢字型家族，視為資源不存在
  - 刪除後查詢原關聯的子字型面，視為資源不存在
  - 其他字型家族不受影響（隔離性）

---

## List Font Families 領域服務

> 描述父層 `ListFontFamilies` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備列出字型家族的權限。需為已認證用戶且角色為 Contributor 以上。
  - Why: 字型家族列表的讀取需要基礎的 read 能力，Subscriber 不具備此權限。
  - When: FontFamiliesController 收到查詢字型家族列表的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### BuildFontFamilyListResponse
- **Actor**: FontFamiliesController
- **Aggregate**: FontFamily
- **參數**: `page`, `per_page`, `include`, `exclude`, `orderby`, `order`
- **Description**:
  - What: 系統查詢所有字型家族，套用分頁、排序與篩選參數，組裝回應。每個字型家族回應中包含 `font_faces` 子字型面列表。
  - Why: 字型家族列表需支援分頁與排序，且每筆結果需包含子字型面資訊。
  - When: 系統需查詢字型家族列表並組裝分頁回應。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `orderby` 僅支援 `id` 或 `include`
  - `order` 限 `asc` / `desc`，預設為 `desc`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 若無字型家族，回傳空陣列
  - `per_page` 預設為 10
  - `page` 預設為 1
  - 指定 `include` 時，結果僅包含指定 ID 的字型家族
  - 指定 `exclude` 時，結果排除指定 ID 的字型家族
  - `orderby` 為 `include` 時，結果依 `include` 陣列中的 ID 順序排列
  - `orderby` 為 `id` 時，依字型家族 ID 排序
  - 回應包含符合條件的字型家族總筆數
  - 回應包含總頁數（= ceil(total / per_page)）
  - 每個字型家族包含 `id`、`theme_json_version`、`font_faces`、`font_family_settings` 欄位

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckCreatePermissions, ValidateCreateInput, InsertFontFamilyRecord | `font-families-create-font-family.feature` | POST `/wp/v2/font-families` |
| CheckReadPermissions, ResolveFontFamilyAccess | `font-families-get-font-family.feature` | GET `/wp/v2/font-families/{id}` |
| CheckUpdatePermissions, ValidateUpdateInput, ApplyFontFamilyUpdate | `font-families-update-font-family.feature` | PUT/PATCH `/wp/v2/font-families/{id}` |
| CheckDeletePermissions, ForceDeleteFontFamily | `font-families-delete-font-family.feature` | DELETE `/wp/v2/font-families/{id}` |
| CheckListPermissions, BuildFontFamilyListResponse | `font-families-list-font-families.feature` | GET `/wp/v2/font-families` |
