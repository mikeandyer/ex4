# Event Storming: Tags Domain Services

> 本 ES 探索的是 Tags 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/tags/` 下各 `.feature` 檔案。

---

## Actors

- **TagsController** [系統]: Tags REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### Tag
> 標籤記錄，為非階層式（non-hierarchical）分類法。每筆標籤記錄代表一個可被指派給文章的標記，用於文章的分類與組織。Tags 無 `parent` 欄位，不支援父子關係。

| 屬性 | 說明 |
|------|------|
| `id` | 標籤的唯一識別碼，由系統自動產生 |
| `name` | 標籤名稱，同一 taxonomy 內不可重複 |
| `slug` | URL 友善名稱，全域唯一；未指定時由 name 自動生成 |
| `description` | 標籤描述，預設為空字串 |
| `taxonomy` | 固定為 `post_tag` |
| `count` | 使用此標籤的文章數量，初始為 0 |
| `link` | 標籤的前台 URL |
| `meta` | 自訂中繼資料（key-value 物件） |

---

## Create Tag 領域服務

> 描述父層 `CreateTag` Command 的內部系統流程，拆解為 4 個獨立的 Domain Service。

### Commands

#### CheckCreateTagPermissions
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: requester_id, requester_role
- **Description**:
  - What: 系統驗證請求者是否具備建立標籤的權限。需要 Editor 以上角色。
  - Why: 標籤的建立會影響全站的分類體系，需確保僅具備足夠權限的用戶可執行。
  - When: TagsController 收到建立標籤的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateCreateTagInput
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: name, slug, description, meta
- **Description**:
  - What: 系統驗證建立標籤的輸入參數，包含 name 必填檢查。
  - Why: 在實際寫入前確保所有輸入合法，避免產生無效的標籤記錄。
  - When: 系統需驗證建立標籤請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `name` 為必填，不得為空字串，否則操作失敗（name is required）
  - `slug` 為選填
  - `description` 為選填，預設為空字串
  - `meta` 為選填，物件格式
- 後置（狀態）:
  - 無

---

#### InsertTagRecord
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: name, slug, description, meta
- **Description**:
  - What: 系統建立標籤記錄，設定 taxonomy 為 `post_tag`，套用預設值（description 為空字串、count 為 0），並處理 meta 設定。
  - Why: 這是建立標籤流程的核心寫入步驟，將標籤資料持久化至資料庫。
  - When: 系統需將標籤資料持久化至資料庫。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `taxonomy` 固定為 `post_tag`
  - `count` 初始為 0
  - `description` 未指定時預設為空字串
  - 指定 `meta` 時，標籤應設定對應的自訂中繼資料

---

#### GenerateUniqueTagSlug
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tag_id, name, slug（選填）
- **Description**:
  - What: 系統為標籤生成唯一的 slug。若未提供自訂 slug，則從 name 自動生成；若 slug 與現有標籤碰撞，自動加上 `-2` 後綴以確保唯一性。
  - Why: slug 作為標籤的 URL 友善名稱必須唯一，系統需自動處理碰撞以確保所有標籤都有可用的永久連結。
  - When: 系統需為標籤生成或確認唯一 slug。

##### Rules
- 前置（狀態）:
  - 標籤必須存在（tag_id 對應的標籤記錄已存在）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 未提供 slug 時，系統應從 name 自動生成 slug
  - 提供自訂 slug 時，標籤的 slug 應為指定值
  - 自動生成的 slug 與現有標籤碰撞時，應自動加上 `-2` 後綴
  - 自訂 slug 與現有標籤碰撞時，應自動加上 `-2` 後綴
  - 生成的 slug 不得為空

---

## Get Tag 領域服務

> 描述父層 `GetTag` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### ResolveTagAccess
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tag_id, requester_id（nullable）, requester_role（nullable）, context
- **Description**:
  - What: 系統根據請求者身份與 context 參數判定存取權限。view 與 embed context 為公開，任何人可存取；edit context 需要已認證且為 Editor 以上角色。
  - Why: 不同 context 有不同的權限需求，edit context 回傳的完整資料需要更高權限。
  - When: 系統需判定某用戶是否有權以指定 context 存取標籤。

##### Rules
- 前置（狀態）:
  - 標籤必須存在（tag_id 對應的標籤記錄必須存在且 taxonomy 為 `post_tag`），否則操作失敗（tag not found）
- 前置（參數）:
  - `context` 為 `edit` 時，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `context` 為 `edit` 時，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### FilterTagResponseByContext
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tagData, context
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，embed context 提供精簡欄位以減少資料傳輸。
  - When: 系統需依照請求的 context 決定標籤回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一
- 後置（狀態）:
  - `view` context 回傳：`id`、`count`、`description`、`link`、`name`、`slug`、`taxonomy`、`meta`
  - `edit` context 回傳：`id`、`count`、`description`、`link`、`name`、`slug`、`taxonomy`、`meta`
  - `embed` context 僅回傳：`id`、`link`、`name`、`slug`、`taxonomy`
  - `embed` context 不包含：`count`、`description`、`meta`

---

## List Tags 領域服務

> 描述父層 `ListTags` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveTagListVisibility
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: requester_id（nullable）, requester_role（nullable）, context
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，驗證 context 參數的使用權限。view 與 embed context 為公開；edit context 需已認證且為 Editor 以上。
  - Why: edit context 回傳含有完整資料的欄位，需確保未授權用戶無法取得。
  - When: 系統需決定某用戶是否有權以指定 context 查詢標籤列表。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 若 `context` 為 `edit`，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 若 `context` 為 `edit`，`requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### ApplyTagQueryFilters
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: search, exclude, include, slug, hide_empty, post, orderby, order
- **Description**:
  - What: 系統將各種查詢參數套用至標籤集合進行篩選，包含關鍵字搜尋（search）、ID 篩選（include/exclude）、slug 篩選、空標籤篩選（hide_empty）、文章關聯篩選（post）。
  - Why: 列表查詢支援多種篩選維度，需逐一套用各查詢條件以縮小結果集。
  - When: 系統需對標籤集合套用多維度查詢條件進行篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 指定 `search` 時，結果僅包含名稱符合關鍵字的標籤
  - 指定 `include` 時，結果僅包含指定 ID 的標籤
  - 指定 `exclude` 時，結果排除指定 ID 的標籤
  - 指定 `slug` 時，結果僅包含指定 slug 的標籤
  - `hide_empty` 為 true 時，結果僅包含 `count > 0` 的標籤
  - `hide_empty` 為 false 時（預設），回傳所有標籤含空標籤
  - 指定 `post` 時，結果僅包含與該文章關聯的標籤
  - 搜尋無結果時回傳空陣列

---

#### BuildPaginatedTagResponse
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tagIds, page, per_page, offset, orderby, order, context
- **Description**:
  - What: 系統對標籤集合執行排序、分頁，並依 context 對每個標籤的回應欄位進行過濾。
  - Why: 標籤列表需支援多種排序方式與分頁機制，並提供總筆數與總頁數資訊。
  - When: 系統需對標籤集合進行排序、分頁組裝，並依 context 過濾各標籤的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `per_page` 不得超過 100，否則操作失敗（per_page must not exceed 100）
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - `orderby` 預設為 `name`，`order` 預設為 `asc`
  - `orderby` 為 `name` 時，依名稱排序
  - `orderby` 為 `id` 時，依標籤 ID 排序
  - `orderby` 為 `slug` 時，依 slug 排序
  - `orderby` 為 `count` 時，依文章數量排序
  - `orderby` 為 `description` 時，依描述排序
  - `orderby` 為 `include` 時，結果依 include 陣列中的 ID 順序排列
  - 指定 `offset` 時，跳過前 N 筆後再依 per_page 取筆
  - 回應應包含符合條件的標籤總筆數（total）
  - 回應應包含總頁數（total_pages = ceil(total / per_page)）
  - `view` / `edit` context：每個標籤回傳完整欄位
  - `embed` context：每個標籤僅回傳精簡欄位（`id`、`link`、`name`、`slug`、`taxonomy`）

---

## Update Tag 領域服務

> 描述父層 `UpdateTag` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckUpdateTagPermissions
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tag_id, requester_id, requester_role
- **Description**:
  - What: 系統驗證請求者是否具備更新指定標籤的權限。需要 Editor 以上角色，且標籤必須存在。
  - Why: 標籤的更新會影響全站的分類體系，需確保僅具備足夠權限的用戶可執行。
  - When: TagsController 收到更新標籤的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
  - 指定的標籤（`tag_id`）必須存在，否則操作失敗（tag not found）
- 前置（參數）:
  - `tag_id` 為必填
- 後置（狀態）:
  - 無

---

#### ApplyTagPartialUpdate
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tag_id, name（nullable）, slug（nullable）, description（nullable）, meta（nullable）
- **Description**:
  - What: 系統對標籤執行部分更新，僅更新請求中提供的欄位（name、slug、description、meta），未提供的欄位保持不變。Tags 為非階層式，不支援 parent 欄位。
  - Why: 實現 PATCH 語義，讓用戶只需傳入要變更的欄位。
  - When: 系統需對標籤主體欄位執行部分更新。

##### Rules
- 前置（狀態）:
  - 標籤必須存在（tag_id 對應的標籤記錄已存在）
- 前置（參數）:
  - `name` 若提供，不得為空
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 可同時更新多個欄位（name、description、slug）
  - 指定 `meta` 時，標籤的自訂中繼資料應更新為指定值

---

#### UpdateTagSlug
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tag_id, slug（nullable）
- **Description**:
  - What: 系統在更新標籤時處理 slug 的更新與唯一性確認。若提供新 slug，需確保不與其他標籤碰撞。
  - Why: slug 的唯一性必須在更新時也被維護。
  - When: 系統需在更新標籤時確認或更新 slug 的唯一性。

##### Rules
- 前置（狀態）:
  - 標籤必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 若提供 `slug`，標籤的 slug 應更新為指定值
  - 若新 slug 與現有標籤碰撞，應自動加上 `-2` 後綴
  - 未提供 `slug` 時，slug 保持不變

---

## Delete Tag 領域服務

> 描述父層 `DeleteTag` Command 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckDeleteTagPermissions
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tag_id, requester_id, requester_role, force
- **Description**:
  - What: 系統驗證請求者是否具備刪除指定標籤的權限，並確認 force 參數的合法性。Tags 不支援回收桶機制，必須帶 `force=true` 才能刪除。需要 Editor 以上角色。
  - Why: 標籤的刪除為不可逆操作，需確保權限與參數合法性；force=true 的強制要求確保呼叫端明確知道這是永久刪除。
  - When: TagsController 收到刪除標籤的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Editor 以上，否則操作失敗（permission denied）
  - 指定的標籤（`tag_id`）必須存在，否則操作失敗（tag not found）
- 前置（參數）:
  - `tag_id` 為必填
  - `force` 必須為 `true`，否則操作失敗（tags do not support trashing）
- 後置（狀態）:
  - 無

---

#### ForceDeleteTag
- **Actor**: TagsController
- **Aggregate**: Tag
- **參數**: tag_id
- **Description**:
  - What: 系統永久刪除標籤。移除標籤記錄本體、所有自訂中繼資料（term_meta）、以及所有文章與該標籤的關聯。因為標籤為非階層式，不存在子標籤 parent 歸零的問題。
  - Why: 提供永久移除標籤的能力，徹底清除標籤及其所有關聯資料。
  - When: 系統需永久刪除標籤及其所有關聯資料。

##### Rules
- 前置（狀態）:
  - 標籤必須存在
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 標籤記錄從資料庫中永久移除
  - 標籤的所有自訂中繼資料（term_meta）一併移除
  - 所有文章與該標籤的關聯（term_relationships）一併移除
  - 刪除後以相同 ID 查詢，視為資源不存在
  - 回傳 `deleted: true` 與 `previous`（被刪除標籤的完整資訊快照）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckCreateTagPermissions | `tags-create-tag.feature` | POST `/wp/v2/tags` |
| ValidateCreateTagInput | `tags-create-tag.feature` | POST `/wp/v2/tags` |
| InsertTagRecord | `tags-create-tag.feature` | POST `/wp/v2/tags` |
| GenerateUniqueTagSlug | `tags-create-tag.feature` | POST `/wp/v2/tags` |
| ResolveTagAccess | `tags-get-tag.feature` | GET `/wp/v2/tags/{id}` |
| FilterTagResponseByContext | `tags-get-tag.feature` | GET `/wp/v2/tags/{id}` |
| ResolveTagListVisibility | `tags-list-tags.feature` | GET `/wp/v2/tags` |
| ApplyTagQueryFilters | `tags-list-tags.feature` | GET `/wp/v2/tags` |
| BuildPaginatedTagResponse | `tags-list-tags.feature` | GET `/wp/v2/tags` |
| CheckUpdateTagPermissions | `tags-update-tag.feature` | PUT/PATCH `/wp/v2/tags/{id}` |
| ApplyTagPartialUpdate | `tags-update-tag.feature` | PUT/PATCH `/wp/v2/tags/{id}` |
| UpdateTagSlug | `tags-update-tag.feature` | PUT/PATCH `/wp/v2/tags/{id}` |
| CheckDeleteTagPermissions | `tags-delete-tag.feature` | DELETE `/wp/v2/tags/{id}` |
| ForceDeleteTag | `tags-delete-tag.feature` | DELETE `/wp/v2/tags/{id}` |
