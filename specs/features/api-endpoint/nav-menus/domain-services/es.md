# Event Storming: Nav Menus Domain Services

> 本 ES 探索的是 Nav Menus 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/nav-menus/` 下各 `.feature` 檔案。

---

## Actors

- **NavMenusController** [系統]: Nav Menus REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。管理導覽選單（nav_menu）的 CRUD 操作。

---

## Aggregates

### NavMenu
> 導覽選單記錄，代表網站上的一組導覽連結集合。每個導覽選單可包含多個選單項目，並可指派至佈景主題定義的選單位置。

| 屬性 | 說明 |
|------|------|
| `id` | 導覽選單的唯一識別碼，由系統自動產生 |
| `name` | 選單名稱，用於識別與管理 |
| `slug` | URL 友善名稱，由 name 自動生成或自訂指定；碰撞時自動加數字後綴去重 |
| `description` | 選單描述，預設空字串 |
| `meta` | 自訂中繼資料物件 |
| `locations` | 已指派的佈景主題選單位置 slug 陣列 |
| `auto_add` | 是否自動將新建立的頁面加入此選單，布林值，預設 false |

---

## Create Nav Menu 領域服務

> 描述父層 `CreateNavMenu` Command 的內部系統流程，拆解為 4 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立導覽選單的權限。僅 Administrator 角色可執行此操作。
  - Why: 導覽選單管理涉及佈景主題配置，需限制為具備佈景主題管理能力的角色。
  - When: NavMenusController 收到建立導覽選單的請求並完成認證後，呼叫本服務驗證權限。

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
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `name`, `slug`（選填）, `description`（選填）, `auto_add`（選填）, `locations`（選填）, `meta`（選填）
- **Description**:
  - What: 系統驗證建立導覽選單的輸入參數，確認 name 為必填且不得為空字串。
  - Why: 名稱是導覽選單的核心識別資料，需在寫入前確保其合法性。
  - When: 系統需驗證建立導覽選單請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `name` 為必填，不得為空字串，否則操作失敗（name is required）
- 後置（狀態）:
  - 無

---

#### InsertNavMenuRecord
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `name`, `slug`（選填）, `description`（選填）, `auto_add`（選填）, `meta`（選填）
- **Description**:
  - What: 系統建立導覽選單記錄，套用預設值（description 預設為空字串、auto_add 預設為 false）。若未提供 slug，由 name 自動生成；若 slug 碰撞，自動加上數字後綴去重。
  - Why: 這是建立導覽選單流程的核心寫入步驟，將參數持久化至資料庫，並確保 slug 唯一。
  - When: 系統需將導覽選單資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 新的 NavMenu 記錄建立並持久化
  - `id` 由系統自動產生
  - `description` 未指定時預設為空字串
  - `auto_add` 未指定時預設為 false
  - 未提供 `slug` 時，由 `name` 自動生成
  - 提供自訂 `slug` 時，使用指定值
  - slug 與現有選單碰撞時，自動加上 `-2` 後綴去重
  - 指定 `meta` 時，設定對應的自訂中繼資料

---

#### AssignMenuLocations
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `menu_id`, `locations`（選填）
- **Description**:
  - What: 系統為指定的導覽選單設定佈景主題選單位置指派。先將此選單從所有先前指派的位置解除關聯，再指派新的位置列表。
  - Why: 選單位置指派是導覽選單與佈景主題之間的關聯設定，需在選單建立後獨立處理。
  - When: 系統需為導覽選單設定或更新選單位置指派。

##### Rules
- 前置（狀態）:
  - 導覽選單必須存在
- 前置（參數）:
  - `locations` 為選填，若提供，每個值需為已註冊的選單位置 slug
- 後置（狀態）:
  - 指定 `locations` 時，導覽選單指派至指定的位置
  - 未指定 `locations` 時，不進行位置指派操作
  - 指派操作使用取代語義（先解除舊指派，再設定新指派）

---

## Get Nav Menu 領域服務

> 描述父層 `GetNavMenu` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `requester_id`, `requester_role`, `menu_id`
- **Description**:
  - What: 系統驗證請求者是否具備取得導覽選單的權限，並確認導覽選單存在。僅 Administrator 角色可執行此操作。
  - Why: 導覽選單管理為管理員專屬功能，需驗證權限與資源存在性。
  - When: NavMenusController 收到取得單一導覽選單的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 導覽選單（`menu_id`）必須存在，否則操作失敗（nav menu not found）
- 前置（參數）:
  - `menu_id` 為必填
- 後置（狀態）:
  - 無

---

#### ResolveNavMenu
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `menu_id`
- **Description**:
  - What: 系統取得指定導覽選單的完整資訊，包含所有屬性欄位及已指派的位置。
  - Why: 讓控制器能回傳導覽選單的詳細資料。
  - When: 系統需取得指定導覽選單的詳細資訊。

##### Rules
- 前置（狀態）:
  - 導覽選單必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳所有欄位：`id`、`name`、`slug`、`description`、`meta`、`locations`、`auto_add`

---

#### FilterNavMenuByContext
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `menuData`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位。view/edit context 回傳完整欄位；embed context 僅回傳精簡欄位（id、name、slug）。
  - Why: 不同使用情境需要不同的欄位範圍，embed 用於嵌入場景僅需精簡資料。
  - When: 系統需依照請求的 context 決定導覽選單回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一
- 後置（狀態）:
  - `view` context 回傳完整欄位：`id`、`name`、`slug`、`description`、`meta`、`locations`、`auto_add`
  - `edit` context 回傳完整欄位：`id`、`name`、`slug`、`description`、`meta`、`locations`、`auto_add`
  - `embed` context 僅回傳精簡欄位：`id`、`name`、`slug`

---

## Update Nav Menu 領域服務

> 描述父層 `UpdateNavMenu` Command 的內部系統流程，拆解為 4 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `requester_id`, `requester_role`, `menu_id`
- **Description**:
  - What: 系統驗證請求者是否具備更新導覽選單的權限，並確認導覽選單存在。僅 Administrator 角色可執行此操作。
  - Why: 更新操作需確保權限合法且操作對象存在。
  - When: NavMenusController 收到更新導覽選單的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 導覽選單（`menu_id`）必須存在，否則操作失敗（nav menu not found）
- 前置（參數）:
  - `menu_id` 為必填
- 後置（狀態）:
  - 無

---

#### ValidateUpdateInput
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `name`（選填）, `slug`（選填）, `description`（選填）, `auto_add`（選填）, `meta`（選填）
- **Description**:
  - What: 系統驗證更新導覽選單的輸入參數。所有欄位皆為選填（部分更新語義）。
  - Why: 確保更新的輸入資料有效性。
  - When: 系統需驗證更新導覽選單請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 導覽選單必須存在
- 前置（參數）:
  - 所有欄位皆為選填
- 後置（狀態）:
  - 無

---

#### ApplyNavMenuPartialUpdate
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `menu_id`, `name`（選填）, `slug`（選填）, `description`（選填）, `auto_add`（選填）, `meta`（選填）
- **Description**:
  - What: 系統對導覽選單執行部分更新，僅更新請求中提供的欄位，未提供的欄位保持不變。可更新名稱、slug、描述、auto_add 設定、自訂中繼資料。
  - Why: 實現部分更新語義，讓使用者只需傳入要變更的欄位。
  - When: 系統需對導覽選單主體欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 導覽選單必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 提供 `name` 時，名稱更新為新值
  - 提供 `slug` 時，slug 更新為新值
  - 提供 `description` 時，描述更新為新值
  - 提供 `auto_add` 時，自動加入設定更新為新值
  - 提供 `meta` 時，自訂中繼資料更新為新值
  - 可同時更新多個欄位

---

#### UpdateMenuLocations
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `menu_id`, `locations`（選填）
- **Description**:
  - What: 系統更新導覽選單的佈景主題選單位置指派。先從所有位置解除此選單的關聯，再指派新的位置列表（取代語義）。
  - Why: 位置指派是獨立於選單主體欄位的關聯設定，需獨立處理更新邏輯。
  - When: 系統需更新導覽選單的位置指派。

##### Rules
- 前置（狀態）:
  - 導覽選單必須存在
- 前置（參數）:
  - `locations` 為選填，若提供，每個值需為已註冊的選單位置 slug
- 後置（狀態）:
  - 指定 `locations` 時，先解除所有舊指派，再設定新的位置指派（取代語義）
  - 未指定 `locations` 時，不進行位置指派操作

---

## Delete Nav Menu 領域服務

> 描述父層 `DeleteNavMenu` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckDeletePermissions
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `requester_id`, `requester_role`, `menu_id`
- **Description**:
  - What: 系統驗證請求者是否具備刪除導覽選單的權限，並確認導覽選單存在。僅 Administrator 角色可執行此操作。
  - Why: 刪除是不可逆操作，需確保權限合法且操作對象存在。
  - When: NavMenusController 收到刪除導覽選單的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 導覽選單（`menu_id`）必須存在，否則操作失敗（nav menu not found）
- 前置（參數）:
  - `menu_id` 為必填
- 後置（狀態）:
  - 無

---

#### ValidateForceDelete
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `force`
- **Description**:
  - What: 系統驗證刪除請求是否帶有 `force=true` 參數。導覽選單不支援回收桶機制，必須強制永久刪除。
  - Why: 導覽選單無回收桶概念，為防止意外操作，要求明確指定 force=true 才能執行刪除。
  - When: 系統需驗證刪除導覽選單的 force 參數。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `force` 必須為 true，否則操作失敗（menus do not support trashing）
- 後置（狀態）:
  - 無

---

#### PermanentlyDeleteNavMenu
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `menu_id`
- **Description**:
  - What: 系統永久刪除指定的導覽選單。刪除後，所屬的選單項目失去選單歸屬關聯（不會被刪除，但不再關聯到任何選單），選單與位置的指派關係自動清除。
  - Why: 讓管理者能移除不需要的導覽選單，同時確保相關聯的選單項目不會被意外刪除。
  - When: 系統需永久移除指定的導覽選單。

##### Rules
- 前置（狀態）:
  - 導覽選單必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 導覽選單記錄從資料庫中永久移除，無法復原
  - 刪除後以相同 `menu_id` 查詢，視為資源不存在
  - 所屬的選單項目失去選單歸屬關聯（不會被刪除，但不再關聯到任何選單）
  - 選單與佈景主題位置的指派關係自動清除
  - 回傳被刪除的導覽選單資訊（含 `deleted: true` 與 `previous` 物件）

---

## List Nav Menus 領域服務

> 描述父層 `ListNavMenus` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢導覽選單列表的權限。僅 Administrator 角色可執行此操作。
  - Why: 導覽選單列表為管理員專屬功能，需驗證權限。
  - When: NavMenusController 收到列表導覽選單的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ApplyMenuQueryFilters
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `search`（選填）, `include`（選填）, `exclude`（選填）, `slug`（選填）
- **Description**:
  - What: 系統將各種查詢參數套用至導覽選單集合進行篩選，包含名稱搜尋（search）、ID 包含（include）、ID 排除（exclude）、slug 篩選。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集。
  - When: 系統需對導覽選單集合套用查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 指定 `search` 時，依名稱進行關鍵字搜尋
  - 指定 `include` 時，結果僅包含指定 ID 的導覽選單
  - 指定 `exclude` 時，結果排除指定 ID 的導覽選單
  - 指定 `slug` 時，結果僅包含指定 slug 的導覽選單
  - 搜尋無結果時回傳空陣列

---

#### BuildPaginatedMenuList
- **Actor**: NavMenusController
- **Aggregate**: NavMenu
- **參數**: `page`, `per_page`, `orderby`, `order`
- **Description**:
  - What: 系統對導覽選單集合執行排序與分頁，提供總筆數與總頁數資訊。預設依 name 升序排列，預設每頁 10 筆。
  - Why: 導覽選單列表需支援排序與分頁機制，並提供完整的分頁導覽資訊。
  - When: 系統需對導覽選單集合進行排序與分頁組裝。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `per_page` 預設為 10
  - `page` 預設為 1
  - `orderby` 預設為 `name`，`order` 預設為 `asc`
  - 支援的 orderby 值：`id`、`name`、`slug`、`include`
  - 支援的 order 值：`asc`、`desc`
  - orderby 為 `include` 時，結果依 include 陣列中的 ID 順序排列
  - 若無導覽選單，回傳空陣列
  - 回應包含符合條件的導覽選單總筆數
  - 回應包含總頁數（= ceil(total / per_page)）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckCreatePermissions + ValidateCreateInput + InsertNavMenuRecord + AssignMenuLocations | `nav-menus-create-nav-menu.feature` | POST `/wp/v2/menus` |
| CheckGetPermissions + ResolveNavMenu + FilterNavMenuByContext | `nav-menus-get-nav-menu.feature` | GET `/wp/v2/menus/{id}` |
| CheckUpdatePermissions + ValidateUpdateInput + ApplyNavMenuPartialUpdate + UpdateMenuLocations | `nav-menus-update-nav-menu.feature` | PUT/PATCH `/wp/v2/menus/{id}` |
| CheckDeletePermissions + ValidateForceDelete + PermanentlyDeleteNavMenu | `nav-menus-delete-nav-menu.feature` | DELETE `/wp/v2/menus/{id}` |
| CheckListPermissions + ApplyMenuQueryFilters + BuildPaginatedMenuList | `nav-menus-list-nav-menus.feature` | GET `/wp/v2/menus` |
