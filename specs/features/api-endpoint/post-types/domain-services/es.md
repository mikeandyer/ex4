# Event Storming: Post Types Domain Services

> 本 ES 探索的是 Post Types 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/post-types/` 下各 `.feature` 檔案。

---

## Actors

- **PostTypesController** [系統]: Post Types REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。本端點為唯讀（READ-ONLY），僅提供 List 和 Get 操作。

---

## Aggregates

### PostType

> 文章類型定義，代表系統中已註冊的內容類型。文章類型為系統級設定，定義一類內容的結構、行為與功能支援。僅 `show_in_rest=true` 的文章類型可透過 API 存取。內建類型包含 post、page、attachment。

| 屬性 | 說明 |
|------|------|
| `slug` | 文章類型的唯一識別碼（如 `post`、`page`、`attachment`） |
| `name` | 文章類型的顯示名稱（如 `Posts`、`Pages`、`Media`） |
| `description` | 文章類型的描述文字 |
| `hierarchical` | 是否為階層式（`true` 表示支援父子關係，如 page；`false` 如 post） |
| `has_archive` | 是否有彙整頁面（`true` 表示有彙整路由） |
| `taxonomies` | 關聯的分類法 slug 陣列（僅包含 `show_in_rest=true` 的分類法） |
| `rest_base` | REST API 的路由基底路徑（如 `posts`、`pages`、`media`） |
| `rest_namespace` | REST API 的命名空間（如 `wp/v2`） |
| `icon` | 文章類型的圖示識別碼 |
| `template` | 文章類型的區塊模板定義 |
| `template_lock` | 模板鎖定設定 |
| `viewable` | 是否可在前台檢視（僅 edit context 回傳） |
| `capabilities` | 此文章類型所需的能力清單（僅 edit context 回傳） |
| `supports` | 此文章類型支援的功能（如 title、editor、thumbnail 等，僅 edit context 回傳） |
| `labels` | 此文章類型的各種介面標籤（僅 edit context 回傳） |
| `visibility` | 此文章類型的可見性設定（僅 edit context 回傳） |

---

## List Post Types 領域服務

> 描述父層 `ListPostTypes` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListPostTypesPermissions
- **Actor**: PostTypesController
- **Aggregate**: PostType
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統驗證請求者的查詢權限。view 與 embed context 公開存取，任何人皆可使用。edit context 需具備編輯任一 REST 文章類型的能力（Contributor 以上）。
  - Why: 文章類型列表在 view/embed context 下為公開資訊，但 edit context 包含系統內部配置（capabilities、supports 等），需限制為有編輯能力的用戶存取。
  - When: PostTypesController 收到查詢文章類型列表的請求後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - 無（view / embed context 下未認證用戶也可查詢）
- 前置（參數）:
  - 若 `context` 為 `edit`，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 若 `context` 為 `edit`，`requester_role` 必須為 Contributor 以上（具備編輯任一 REST 文章類型的能力），否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### BuildPostTypeListResponse
- **Actor**: PostTypesController
- **Aggregate**: PostType
- **參數**: `context`（可選，預設 `view`）
- **Description**:
  - What: 系統取得所有 `show_in_rest=true` 的已註冊文章類型，以 slug 為 key 的物件格式回傳（非陣列），並依 `context` 過濾每個文章類型的回傳欄位。
  - Why: 文章類型列表的回傳格式為以 slug 為 key 的物件，且不同 context 需要不同的欄位範圍。
  - When: 系統需將文章類型集合組裝為最終回應。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 若提供，必須為 `view`、`edit`、`embed` 之一
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 僅回傳 `show_in_rest=true` 的文章類型
  - 回傳格式為以 slug 為 key 的 JSON 物件，非陣列
  - 內建文章類型包含 `post`、`page`、`attachment`
  - 自訂文章類型若設定 `show_in_rest=true` 也會出現在列表中
  - `view` context 回傳欄位：`name`、`slug`、`description`、`hierarchical`、`has_archive`、`taxonomies`、`rest_base`、`rest_namespace`、`icon`、`template`、`template_lock`
  - `edit` context 回傳所有欄位，額外包含：`viewable`、`capabilities`、`supports`、`labels`、`visibility`
  - `embed` context 僅回傳精簡欄位：`name`、`slug`、`icon`、`rest_base`、`rest_namespace`、`template`、`template_lock`
  - `taxonomies` 陣列僅包含 `show_in_rest=true` 的關聯分類法
  - 內建文章類型的分類法關聯：
    - `post`：`category`、`post_tag`
    - `page`：空陣列
    - `attachment`：空陣列

---

## Get Post Type 領域服務

> 描述父層 `GetPostType` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### ResolvePostTypeAccessPermission
- **Actor**: PostTypesController
- **Aggregate**: PostType
- **參數**: `requester_id`（nullable）, `requester_role`（nullable）, `type_slug`, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統驗證請求者是否有權存取指定的文章類型。view 與 embed context 公開存取，任何人可查看已註冊且 `show_in_rest=true` 的文章類型。edit context 需具備該特定文章類型的編輯能力。
  - Why: 不同 context 有不同的權限需求。公開 context 允許前端應用發現可用的內容類型，但 edit context 包含敏感的系統配置資訊。
  - When: 系統需判定某用戶是否有權存取指定的文章類型。

##### Rules
- 前置（狀態）:
  - 指定的文章類型（`type_slug`）必須為已註冊且 `show_in_rest=true`，否則操作失敗（type not found）
  - `type_slug` 不得為空，否則操作失敗（type not found）
- 前置（參數）:
  - 若 `context` 為 `edit`，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 若 `context` 為 `edit`，`requester_role` 必須具備該特定文章類型的編輯能力（Contributor 以上），否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### FilterPostTypeByContext
- **Actor**: PostTypesController
- **Aggregate**: PostType
- **參數**: `type_data`, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統根據 `context` 參數過濾單一文章類型的回傳欄位。
  - Why: 不同 context 需要不同的欄位範圍，view 回傳基本結構資訊，edit 回傳含 capabilities/supports 的完整配置，embed 僅回傳精簡識別資訊。
  - When: 系統需依 context 過濾單一文章類型的回應欄位。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 若提供，必須為 `view`、`edit`、`embed` 之一
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `view` context 回傳欄位：`name`、`slug`、`description`、`hierarchical`、`has_archive`、`taxonomies`、`rest_base`、`rest_namespace`、`icon`、`template`、`template_lock`
  - `view` context 不包含 `viewable`、`capabilities`、`supports`、`labels`、`visibility`
  - `edit` context 回傳所有欄位，額外包含：`viewable`、`capabilities`、`supports`、`labels`、`visibility`
  - `embed` context 僅回傳精簡欄位：`name`、`slug`、`icon`、`rest_base`、`rest_namespace`、`template`、`template_lock`
  - `embed` context 不包含 `description`、`hierarchical`、`taxonomies`、`has_archive`
  - `taxonomies` 陣列僅包含 `show_in_rest=true` 的關聯分類法

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckListPostTypesPermissions, BuildPostTypeListResponse | `post-types-list-post-types.feature` | GET `/wp/v2/types` |
| ResolvePostTypeAccessPermission, FilterPostTypeByContext | `post-types-get-post-type.feature` | GET `/wp/v2/types/{type}` |
