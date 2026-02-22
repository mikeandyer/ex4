# Event Storming: Categories Domain Services

> 本 ES 探索的是 Categories（分類）的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/categories/` 下各 `.feature` 檔案。

---

## Actors

- **CategoriesController** [系統]: Categories REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Category
> 分類記錄，屬於階層式分類法（taxonomy=category）。分類用於組織文章，支援父子階層結構。任何人可讀取（view/embed context），但建立、更新、刪除需 Editor 以上角色。

| 屬性 | 說明 |
|------|------|
| `id` | 分類的唯一識別碼，由系統自動產生 |
| `name` | 分類名稱，用於顯示；同 taxonomy 下不可重複 |
| `slug` | URL 友善名稱，由系統自動生成或由用戶自訂；必須唯一 |
| `description` | 分類描述，預設為空字串 |
| `taxonomy` | 固定為 `category`，不可變更 |
| `parent` | 父分類的 ID，0 表示頂層分類；支援多層巢狀 |
| `count` | 關聯文章數量，初始為 0；由系統自動維護 |
| `link` | 分類的永久連結 |
| `meta` | 自訂中繼資料（key-value 物件） |

---

## Create Category 領域服務

> 描述父層 `CreateCategory` Command 的內部系統流程，拆解為 4 個獨立的 Domain Service。

### Commands

#### CheckCreateCategoryPermissions
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備建立分類的權限（manage_categories 能力）。僅 Editor 以上角色可建立分類。
  - Why: 分類為全站共用的內容組織結構，需在寫入前確認權限，避免無權限操作。
  - When: CategoriesController 收到建立分類的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateCategoryInput
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `name`, `slug`（可選）, `description`（可選）, `parent`（可選）, `meta`（可選）
- **Description**:
  - What: 系統驗證建立分類的所有輸入參數，包含必填欄位（name）、parent 有效性檢查。
  - Why: 在實際寫入資料庫前確保所有輸入合法，特別是 parent 必須為已存在的分類 ID，以維護階層結構的完整性。
  - When: 系統需驗證建立分類請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `name` 為必填，未提供或為空字串時操作失敗（name is required）
  - `parent` 若提供，必須為已存在的分類 ID，否則操作失敗（parent category not found）
- 後置（狀態）:
  - 無

---

#### InsertCategoryRecord
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `name`, `description`（可選）, `parent`（可選）, `meta`（可選）
- **Description**:
  - What: 系統建立分類記錄，taxonomy 固定為 category，套用預設值（description=""、parent=0、count=0），並處理自訂中繼資料設定。
  - Why: 這是建立分類流程的核心寫入步驟，將參數持久化至資料庫，並確保預設值符合業務規範。
  - When: 系統需將分類資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `taxonomy` 固定為 `category`
  - `description` 未指定時預設為空字串
  - `parent` 未指定時預設為 0（頂層分類）
  - `count` 初始為 0
  - 指定 `parent` 時，分類應建立為該父分類的子分類
  - 支援多層巢狀子分類建立
  - 指定 `meta` 時，分類應設定對應的自訂中繼資料

---

#### GenerateCategoryUniqueSlug
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_id`, `name`, `slug`（可選）
- **Description**:
  - What: 系統為分類生成唯一的 slug。若未提供自訂 slug，則從 name 自動生成；若 slug 與現有分類碰撞，自動加上 "-2" 後綴以確保唯一性。
  - Why: slug 作為分類的 URL 友善名稱必須唯一，系統需自動處理碰撞。
  - When: 系統需為分類生成或確認唯一 slug。

##### Rules
- 前置（狀態）:
  - 分類必須存在（category_id 對應的分類記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 未提供 slug 時，系統應從 name 自動生成 slug
  - 提供自訂 slug 時，分類的 slug 應為指定值
  - 自動生成的 slug 與現有分類碰撞時，應自動加上 "-2" 後綴
  - 自訂 slug 與現有分類碰撞時，應自動加上 "-2" 後綴

---

## Get Category 領域服務

> 描述父層 `GetCategory` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### ResolveCategoryAccess
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_id`, `requester_id`（nullable）, `requester_role`（nullable）, `context`
- **Description**:
  - What: 系統根據請求的 context 與請求者身份，判定請求者是否有權存取該分類。view/embed context 為公開存取，edit context 需 Editor 以上。
  - Why: 分類為公開資源，但 edit context 包含管理用途欄位，需限制存取權限。
  - When: 系統需判定某用戶是否有權以指定 context 存取指定分類。

##### Rules
- 前置（狀態）:
  - 分類必須存在，否則操作失敗（category not found）
- 前置（參數）:
  - `context` 為 edit 時，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `context` 為 edit 時，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - view / embed context 為公開存取，任何人（含未認證）皆可存取
  - edit context 僅 Editor 以上可存取

---

#### FilterCategoryResponseByContext
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_data`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，embed context 僅回傳精簡欄位，view/edit 回傳完整資訊。
  - When: 系統需依照請求的 context 決定分類回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 view、edit 或 embed 之一
- 後置（狀態）:
  - view context 回傳完整欄位：id、count、description、link、name、slug、taxonomy、parent、meta
  - edit context 回傳完整欄位（同 view）
  - embed context 僅回傳精簡欄位：id、link、name、slug、taxonomy
  - embed context 不包含 description、count、parent、meta

---

## List Categories 領域服務

> 描述父層 `ListCategories` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListCategoriesPermissions
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `context`（nullable）
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，驗證請求者是否有權以指定 context 查詢分類列表。view/embed context 為公開存取，edit context 需 Editor 以上。
  - Why: 分類列表的 view/embed context 為公開資源，但 edit context 包含管理欄位，需限制權限。
  - When: 系統需決定某用戶是否有權以指定 context 查詢分類列表。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 為 edit 時，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `context` 為 edit 時，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - view / embed context 為公開存取，無需認證

---

#### ApplyCategoryQueryFilters
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `search`（nullable）, `parent`（nullable）, `hide_empty`（nullable）, `include`（nullable）, `exclude`（nullable）, `slug`（nullable）, `post`（nullable）
- **Description**:
  - What: 系統將各種查詢參數套用至分類集合進行篩選，包含搜尋（search）、父分類篩選（parent）、空分類隱藏（hide_empty）、ID 包含/排除（include/exclude）、slug 篩選、文章篩選（post）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用查詢條件以縮小結果集。
  - When: 系統需對分類集合套用多維度查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 指定 search 時，對分類名稱進行搜尋
  - 搜尋無結果時回傳空陣列
  - 指定 parent 為 0 時，僅回傳頂層分類
  - 指定 parent 為特定 ID 時，僅回傳該父分類的直接子分類
  - hide_empty 為 true 時，僅回傳 count > 0 的分類
  - hide_empty 為 false 時，回傳所有分類（含空分類）
  - 指定 include 時，結果僅包含指定 ID 的分類
  - 指定 exclude 時，結果排除指定 ID 的分類
  - 指定 slug 時，結果僅包含指定 slug 的分類
  - 指定 post 時，結果僅包含該文章關聯的分類

---

#### BuildCategoryPaginatedResponse
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_ids`, `page`, `per_page`, `orderby`, `order`, `context`
- **Description**:
  - What: 系統對分類 ID 集合執行排序、分頁，並依 context 對每個分類的回應欄位進行過濾。
  - Why: 分類列表需支援多種排序方式與分頁機制，並提供總筆數與總頁數資訊。
  - When: 系統需對分類 ID 集合進行排序、分頁組裝，並依 context 過濾各分類的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - `orderby` 預設為 name，`order` 預設為 asc
  - `orderby` 為 name 時，依分類名稱排序
  - `orderby` 為 id 時，依分類 ID 排序
  - `orderby` 為 slug 時，依 slug 排序
  - `orderby` 為 count 時，依關聯文章數量排序
  - `orderby` 為 description 時，依描述排序
  - `orderby` 為 include 時，依 include 陣列中的 ID 順序排列
  - 回應應包含符合條件的分類總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - view context（預設）：每個分類回傳完整欄位
  - edit context：每個分類回傳完整欄位
  - embed context：每個分類僅回傳精簡欄位（id、link、name、slug、taxonomy）

---

## Update Category 領域服務

> 描述父層 `UpdateCategory` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdateCategoryPermissions
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_id`, `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備更新指定分類的權限（manage_categories 能力）。需 Editor 以上角色。
  - Why: 更新分類前必須確保請求者具備相應權限，避免未授權操作。
  - When: CategoriesController 收到更新分類的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
  - 分類必須存在，否則操作失敗（category not found）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateUpdateCategoryInput
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_id`, `name`（nullable）, `parent`（nullable）
- **Description**:
  - What: 系統驗證更新分類的輸入參數。檢查 name 若提供不可為空、parent 必須為已存在的分類 ID 且不可為自身。
  - Why: 確保輸入資料的有效性，防止階層結構的循環參照與無效資料寫入。
  - When: 系統需驗證更新分類請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 分類必須存在
- 前置（參數）:
  - `name` 若提供，不可為空字串
  - `parent` 若提供，不可為分類自身的 ID，否則操作失敗（category cannot be its own parent）
  - `parent` 若提供，必須為已存在的分類 ID 或 0，否則操作失敗（parent category not found）
- 後置（狀態）:
  - 無

---

#### ApplyCategoryPartialUpdate
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_id`, `name`（nullable）, `description`（nullable）, `slug`（nullable）, `parent`（nullable）, `meta`（nullable）
- **Description**:
  - What: 系統對分類執行部分更新，僅更新請求中提供的欄位。支援 re-parenting（將頂層分類移為子分類，或將子分類移為頂層）。
  - Why: 實現 PATCH 語義，讓用戶只需傳入要變更的欄位。
  - When: 系統需對分類欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 分類必須存在（category_id 對應的分類記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 指定 `name` 時，分類名稱應更新為指定值
  - 指定 `description` 時，分類描述應更新為指定值
  - 指定 `slug` 時，分類 slug 應更新為指定值
  - 指定 `parent` 為有效分類 ID 時，分類應移為該父分類的子分類（re-parenting）
  - 指定 `parent` 為 0 時，分類應移為頂層分類
  - 指定 `meta` 時，自訂中繼資料應更新為指定值
  - 可同時更新多個欄位

---

## Delete Category 領域服務

> 描述父層 `DeleteCategory` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeleteCategoryPermissions
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_id`, `requester_id`, `requester_role`, `force`
- **Description**:
  - What: 系統驗證請求者是否具備刪除分類的權限（delete_categories 能力），並驗證 force 參數。分類不支援回收桶機制，必須帶 force=true 才能刪除。
  - Why: 分類不支援軟刪除，需確認 force=true 避免意外操作；同時需確認權限。
  - When: CategoriesController 收到刪除分類的請求並完成認證後，呼叫本服務。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
  - 分類必須存在，否則操作失敗（category not found）
- 前置（參數）:
  - `force` 必須為 true，否則操作失敗（categories do not support trashing）
- 後置（狀態）:
  - 無

---

#### ForceDeleteCategory
- **Actor**: CategoriesController
- **Aggregate**: Category
- **參數**: `category_id`
- **Description**:
  - What: 系統永久刪除分類。同時移除文章與該分類的關聯、移除所有 term_meta。若被刪除的分類有子分類，子分類的 parent 自動歸零（變為頂層分類）。
  - Why: 分類不支援回收桶，刪除即為永久刪除。需同時處理階層結構與關聯資料的清理。
  - When: 系統需永久刪除分類及其所有關聯資料。

##### Rules
- 前置（狀態）:
  - 分類必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 分類應從資料庫中永久移除
  - 文章與該分類的關聯應自動移除
  - 分類的所有 term_meta 應一併移除
  - 若被刪除的分類有子分類，所有子分類的 parent 應歸零（變為 0，即頂層分類）
  - 回傳被刪除分類的快照資訊（deleted: true, previous: {...}）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | 父層 API Operation |
|----------------|--------------------------|-------------------|
| CheckCreateCategoryPermissions | `categories-create-category.feature` | CreateCategory |
| ValidateCreateCategoryInput | `categories-create-category.feature` | CreateCategory |
| InsertCategoryRecord | `categories-create-category.feature` | CreateCategory |
| GenerateCategoryUniqueSlug | `categories-create-category.feature` | CreateCategory |
| ResolveCategoryAccess | `categories-get-category.feature` | GetCategory |
| FilterCategoryResponseByContext | `categories-get-category.feature` | GetCategory |
| CheckListCategoriesPermissions | `categories-list-categories.feature` | ListCategories |
| ApplyCategoryQueryFilters | `categories-list-categories.feature` | ListCategories |
| BuildCategoryPaginatedResponse | `categories-list-categories.feature` | ListCategories |
| CheckUpdateCategoryPermissions | `categories-update-category.feature` | UpdateCategory |
| ValidateUpdateCategoryInput | `categories-update-category.feature` | UpdateCategory |
| ApplyCategoryPartialUpdate | `categories-update-category.feature` | UpdateCategory |
| CheckDeleteCategoryPermissions | `categories-delete-category.feature` | DeleteCategory |
| ForceDeleteCategory | `categories-delete-category.feature` | DeleteCategory |
