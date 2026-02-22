# Event Storming: Nav Menu Items Domain Services

> 本 ES 探索的是 Nav Menu Items 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/nav-menu-items/` 下各 `.feature` 檔案。

---

## Actors

- **NavMenuItemsController** [系統]: Nav Menu Items REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。管理選單項目（nav_menu_item）的 CRUD 操作。

---

## Aggregates

### NavMenuItem
> 選單項目記錄，代表導覽選單中的一個連結項目。支援多種類型（自訂連結、文章類型、分類法、文章類型封存頁），每個選單項目僅歸屬於一個導覽選單。

| 屬性 | 說明 |
|------|------|
| `id` | 選單項目的唯一識別碼，由系統自動產生 |
| `title` | 選單項目的顯示標題（含 rendered / raw） |
| `url` | 連結的目標 URL |
| `status` | 發布狀態，僅允許 `publish` 或 `draft` |
| `type` | 選單項目類型：`custom`、`post_type`、`taxonomy`、`post_type_archive` |
| `type_label` | 類型的可讀標籤（唯讀，系統自動產生） |
| `object` | 關聯物件類型（如 `post`、`page`、`category`） |
| `object_id` | 關聯物件的 ID |
| `parent` | 父選單項目 ID（0 表示頂層項目） |
| `menu_order` | 排序順序，預設為 1 |
| `target` | 連結開啟方式（如 `_blank`） |
| `classes` | CSS class 陣列 |
| `xfn` | XFN 關係陣列 |
| `attr_title` | 連結的 HTML title 屬性 |
| `description` | 選單項目的描述文字 |
| `invalid` | 是否為無效連結（唯讀，系統自動偵測） |
| `meta` | 自訂中繼資料物件 |
| `menus` | 所屬導覽選單的 ID |

---

## Create Nav Menu Item 領域服務

> 描述父層 `CreateNavMenuItem` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckCreatePermissions
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立選單項目的權限。僅 Administrator 角色可執行此操作。
  - Why: 選單項目管理涉及佈景主題配置，需限制為具備佈景主題管理能力的角色。
  - When: NavMenuItemsController 收到建立選單項目的請求並完成認證後，呼叫本服務驗證權限。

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
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `type`, `menus`, `title`（選填）, `url`（選填）, `object`（選填）, `object_id`（選填）, `status`（選填）, `parent`（選填）, `menu_order`（選填）, `target`（選填）, `classes`（選填）, `xfn`（選填）, `attr_title`（選填）, `description`（選填）
- **Description**:
  - What: 系統驗證建立選單項目的所有輸入參數，包含必填欄位檢查、類型特定驗證（custom 需 title + url、post_type 需 object + object_id、taxonomy 需 object + object_id）。
  - Why: 不同類型的選單項目有不同的必填欄位需求，需在實際寫入前確保所有輸入合法。
  - When: 系統需驗證建立選單項目請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `type` 為必填，有效值為 `custom`、`post_type`、`taxonomy`、`post_type_archive`，否則操作失敗（type is required）
  - `menus` 為必填，需為有效的導覽選單 ID，否則操作失敗（menus is required）
  - 當 `type` 為 `custom` 時，`title` 為必填，否則操作失敗（title is required for custom type）
  - 當 `type` 為 `custom` 時，`url` 為必填，否則操作失敗（url is required for custom type）
  - 當 `type` 為 `post_type` 時，`object` 為必填，否則操作失敗（object is required for post_type type）
  - 當 `type` 為 `post_type` 時，`object_id` 為必填，否則操作失敗（object_id is required for post_type type）
  - 當 `type` 為 `taxonomy` 時，`object` 為必填，否則操作失敗（object is required for taxonomy type）
  - 當 `type` 為 `taxonomy` 時，`object_id` 為必填，否則操作失敗（object_id is required for taxonomy type）
- 後置（狀態）:
  - 無

---

#### InsertNavMenuItemRecord
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `type`, `menus`, `title`（選填）, `url`（選填）, `object`（選填）, `object_id`（選填）, `status`（選填）, `parent`（選填）, `menu_order`（選填）, `target`（選填）, `classes`（選填）, `xfn`（選填）, `attr_title`（選填）, `description`（選填）
- **Description**:
  - What: 系統建立選單項目記錄，套用預設值（status 預設為 publish、parent 預設為 0、menu_order 預設為 1），並將選單項目歸屬至指定的導覽選單。classes 和 xfn 以陣列接收並儲存。
  - Why: 這是建立選單項目流程的核心寫入步驟，將參數持久化至資料庫。
  - When: 系統需將選單項目資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 新的 NavMenuItem 記錄建立並持久化
  - `id` 由系統自動產生
  - `status` 未指定時預設為 `publish`
  - `parent` 未指定時預設為 0（頂層項目）
  - `menu_order` 未指定時預設為 1
  - `classes` 和 `xfn` 以陣列形式儲存
  - 選單項目歸屬至指定的導覽選單（`menus`）
  - 每個選單項目僅歸屬於一個導覽選單

---

## Get Nav Menu Item 領域服務

> 描述父層 `GetNavMenuItem` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `requester_id`, `requester_role`, `item_id`
- **Description**:
  - What: 系統驗證請求者是否具備取得選單項目的權限，並確認選單項目存在。僅 Administrator 角色可執行此操作。
  - Why: 選單項目管理為管理員專屬功能，需驗證權限與資源存在性。
  - When: NavMenuItemsController 收到取得單一選單項目的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 選單項目（`item_id`）必須存在，否則操作失敗（menu item not found）
- 前置（參數）:
  - `item_id` 為必填
- 後置（狀態）:
  - 無

---

#### ResolveNavMenuItem
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `item_id`
- **Description**:
  - What: 系統取得指定選單項目的完整資訊，包含所有屬性欄位。
  - Why: 讓控制器能回傳選單項目的詳細資料。
  - When: 系統需取得指定選單項目的詳細資訊。

##### Rules
- 前置（狀態）:
  - 選單項目必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳所有欄位：`id`、`title`、`url`、`status`、`type`、`type_label`、`object`、`object_id`、`parent`、`menu_order`、`target`、`classes`、`xfn`、`attr_title`、`description`、`invalid`、`meta`、`menus`

---

#### FilterNavMenuItemByContext
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `itemData`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位。view context 回傳標準欄位，title 僅含 rendered；edit context 額外包含 title 的 raw 欄位；embed context 僅回傳精簡欄位（id、title、url、type）。
  - Why: 不同使用情境需要不同的欄位範圍，embed 用於嵌入場景僅需精簡資料。
  - When: 系統需依照請求的 context 決定選單項目回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一
- 後置（狀態）:
  - `view` context 回傳所有欄位，title 僅含 rendered
  - `edit` context 回傳所有欄位，title 額外含 raw
  - `embed` context 僅回傳精簡欄位：`id`、`title`（rendered）、`url`、`type`

---

## Update Nav Menu Item 領域服務

> 描述父層 `UpdateNavMenuItem` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdatePermissions
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `requester_id`, `requester_role`, `item_id`
- **Description**:
  - What: 系統驗證請求者是否具備更新選單項目的權限，並確認選單項目存在。僅 Administrator 角色可執行此操作。
  - Why: 更新操作需確保權限合法且操作對象存在。
  - When: NavMenuItemsController 收到更新選單項目的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 選單項目（`item_id`）必須存在，否則操作失敗（menu item not found）
- 前置（參數）:
  - `item_id` 為必填
- 後置（狀態）:
  - 無

---

#### ValidateUpdateInput
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `item_id`, `title`（選填）, `url`（選填）, `status`（選填）, `parent`（選填）, `menu_order`（選填）, `target`（選填）, `classes`（選填）, `xfn`（選填）, `attr_title`（選填）, `description`（選填）
- **Description**:
  - What: 系統驗證更新請求的輸入參數。與建立時相同的類型特定驗證規則仍然適用，所有欄位皆為選填（部分更新語義）。
  - Why: 確保更新的輸入資料有效性，防止無效資料寫入系統。
  - When: 系統需驗證更新選單項目請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 選單項目必須存在
- 前置（參數）:
  - 所有欄位皆為選填
  - `status` 若提供，僅允許 `draft` 或 `publish`
- 後置（狀態）:
  - 無

---

#### ApplyNavMenuItemPartialUpdate
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `item_id`, `title`（選填）, `url`（選填）, `status`（選填）, `parent`（選填）, `menu_order`（選填）, `target`（選填）, `classes`（選填）, `xfn`（選填）, `attr_title`（選填）, `description`（選填）
- **Description**:
  - What: 系統對選單項目執行部分更新，僅更新請求中提供的欄位，未提供的欄位保持不變。可更新標題、URL、狀態、父子關係、排序、開啟方式、CSS classes 等。
  - Why: 實現部分更新語義，讓使用者只需傳入要變更的欄位。
  - When: 系統需對選單項目執行部分更新。

##### Rules
- 前置（狀態）:
  - 選單項目必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 提供 `title` 時，標題更新為新值
  - 提供 `url` 時，URL 更新為新值
  - 提供 `status` 時，狀態更新為新值
  - 提供 `parent` 時，父子關係更新（0 表示頂層）
  - 提供 `menu_order` 時，排序更新為新值
  - 提供 `target` 時，開啟方式更新為新值
  - 提供 `classes` 時，CSS classes 更新為新值
  - 可同時更新多個欄位

---

## Delete Nav Menu Item 領域服務

> 描述父層 `DeleteNavMenuItem` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckDeletePermissions
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `requester_id`, `requester_role`, `item_id`
- **Description**:
  - What: 系統驗證請求者是否具備刪除選單項目的權限，並確認選單項目存在。僅 Administrator 角色可執行此操作。
  - Why: 刪除是不可逆操作，需確保權限合法且操作對象存在。
  - When: NavMenuItemsController 收到刪除選單項目的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 選單項目（`item_id`）必須存在，否則操作失敗（menu item not found）
- 前置（參數）:
  - `item_id` 為必填
- 後置（狀態）:
  - 無

---

#### ValidateForceDelete
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `force`
- **Description**:
  - What: 系統驗證刪除請求是否帶有 `force=true` 參數。選單項目不支援回收桶機制，必須強制永久刪除。
  - Why: 選單項目無回收桶概念，為防止意外操作，要求明確指定 force=true 才能執行刪除。
  - When: 系統需驗證刪除選單項目的 force 參數。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `force` 必須為 true，否則操作失敗（menu items do not support trashing）
- 後置（狀態）:
  - 無

---

#### PermanentlyDeleteNavMenuItem
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `item_id`
- **Description**:
  - What: 系統永久刪除指定的選單項目。刪除後，該選單項目的子項目（parent 指向此項目的選單項目）的 parent 欄位自動重設為 0（提升為頂層項目）。
  - Why: 讓管理者能移除不需要的選單項目，並確保子項目在父項目被刪除後仍可正常運作。
  - When: 系統需永久移除指定的選單項目。

##### Rules
- 前置（狀態）:
  - 選單項目必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 選單項目記錄從資料庫中永久移除，無法復原
  - 刪除後以相同 `item_id` 查詢，視為資源不存在
  - 原本 parent 指向此選單項目的子項目，其 `parent` 欄位自動重設為 0（提升為頂層項目）
  - 回傳被刪除的選單項目資訊（含 `deleted: true` 與 `previous` 物件）

---

## List Nav Menu Items 領域服務

> 描述父層 `ListNavMenuItems` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢選單項目列表的權限。僅 Administrator 角色可執行此操作。
  - Why: 選單項目列表為管理員專屬功能，需驗證權限。
  - When: NavMenuItemsController 收到列表選單項目的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ApplyMenuItemQueryFilters
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `menus`（選填）, `status`（選填）, `search`（選填）, `orderby`（選填）, `order`（選填）
- **Description**:
  - What: 系統將各種查詢參數套用至選單項目集合進行篩選，包含導覽選單篩選（menus）、狀態篩選（status）、關鍵字搜尋（search）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集。
  - When: 系統需對選單項目集合套用查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 指定 `menus` 時，結果僅包含該導覽選單的選單項目
  - 指定 `status` 時，結果僅包含該狀態的選單項目（預設為 `publish`）
  - 指定 `search` 時，對標題進行關鍵字搜尋

---

#### BuildPaginatedMenuItemList
- **Actor**: NavMenuItemsController
- **Aggregate**: NavMenuItem
- **參數**: `page`, `per_page`, `orderby`, `order`
- **Description**:
  - What: 系統對選單項目集合執行排序與分頁，提供總筆數與總頁數資訊。預設依 menu_order 升序排列，預設每頁 100 筆。
  - Why: 選單項目列表需支援排序與分頁機制，並提供完整的分頁導覽資訊。
  - When: 系統需對選單項目集合進行排序與分頁組裝。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `per_page` 預設為 100
  - `page` 預設為 1
  - `orderby` 預設為 `menu_order`，`order` 預設為 `asc`
  - 支援的 orderby 值：`menu_order`、`id`、`date`、`title`
  - 支援的 order 值：`asc`、`desc`
  - 若無選單項目，回傳空陣列
  - 回應包含符合條件的選單項目總筆數
  - 回應包含總頁數（= ceil(total / per_page)）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckCreatePermissions + ValidateCreateInput + InsertNavMenuItemRecord | `nav-menu-items-create-nav-menu-item.feature` | POST `/wp/v2/menu-items` |
| CheckGetPermissions + ResolveNavMenuItem + FilterNavMenuItemByContext | `nav-menu-items-get-nav-menu-item.feature` | GET `/wp/v2/menu-items/{id}` |
| CheckUpdatePermissions + ValidateUpdateInput + ApplyNavMenuItemPartialUpdate | `nav-menu-items-update-nav-menu-item.feature` | PUT/PATCH `/wp/v2/menu-items/{id}` |
| CheckDeletePermissions + ValidateForceDelete + PermanentlyDeleteNavMenuItem | `nav-menu-items-delete-nav-menu-item.feature` | DELETE `/wp/v2/menu-items/{id}` |
| CheckListPermissions + ApplyMenuItemQueryFilters + BuildPaginatedMenuItemList | `nav-menu-items-list-nav-menu-items.feature` | GET `/wp/v2/menu-items` |
