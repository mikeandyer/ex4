# Event Storming: Taxonomies Domain Services

> 本 ES 探索的是 Taxonomies 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/taxonomies/` 下各 `.feature` 檔案。

---

## Actors

- **TaxonomiesController** [系統]: Taxonomies REST API 控制器。負責接收 HTTP 請求，並將業務參數委派給對應的 Domain Service 執行。此端點為唯讀（READ-ONLY），僅提供 List 和 Get 操作，不支援建立、更新或刪除。

---

## Aggregates

### Taxonomy
> 分類法定義記錄，為系統內建或由外掛註冊的分類結構定義。每個 Taxonomy 描述一種分類方式（如 Categories 為階層式、Tags 為非階層式），定義了該分類法的名稱、結構特性、關聯的文章類型等中繼屬性。Taxonomy 本身不可透過 API 建立或修改，為唯讀資源。

| 屬性 | 說明 |
|------|------|
| `name` | 分類法的顯示名稱（如 `Categories`、`Tags`） |
| `slug` | 分類法的唯一識別碼（如 `category`、`post_tag`） |
| `description` | 分類法的描述文字 |
| `hierarchical` | 是否為階層式分類法（布林值）；`true` 表示支援父子關係（如 Categories），`false` 表示平面結構（如 Tags） |
| `types` | 關聯的文章類型陣列（如 `["post"]`），表示哪些文章類型可使用此分類法 |
| `rest_base` | REST API 的 base path（如 `categories`、`tags`） |
| `rest_namespace` | REST API 的 namespace（如 `wp/v2`） |
| `capabilities` | 權限能力定義物件（僅 edit context 回傳） |
| `labels` | 介面標籤定義物件（僅 edit context 回傳） |
| `show_cloud` | 是否在標籤雲中顯示（僅 edit context 回傳） |
| `visibility` | 可見性設定物件（僅 edit context 回傳） |

---

## List Taxonomies 領域服務

> 描述父層 `ListTaxonomies` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### ResolveListTaxonomiesVisibility
- **Actor**: TaxonomiesController
- **Aggregate**: Taxonomy
- **參數**: requester_id（nullable）, requester_role（nullable）, context
- **Description**:
  - What: 系統根據請求者的認證狀態與角色，驗證 context 參數的使用權限。view 與 embed context 為公開，任何人（含未認證）可存取；edit context 需已認證且具備任一 taxonomy 的 assign_terms 能力（Editor 以上）。
  - Why: edit context 回傳含有 capabilities、labels 等進階資料，需確保未授權用戶無法取得。
  - When: 系統需決定某用戶是否有權以指定 context 查詢分類法列表。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 若 `context` 為 `edit`，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - 若 `context` 為 `edit`，`requester_role` 必須為 Editor 以上（具備 assign_terms 能力），否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### ApplyTaxonomyFilters
- **Actor**: TaxonomiesController
- **Aggregate**: Taxonomy
- **參數**: type
- **Description**:
  - What: 系統取得所有已註冊且公開的分類法，並依 type 參數進一步篩選僅與指定文章類型關聯的分類法。
  - Why: 不同文章類型關聯不同的分類法，需支援依文章類型篩選以回傳相關的分類法。
  - When: 系統需對分類法集合套用文章類型篩選條件。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `type` 為選填，文章類型 slug
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 僅回傳公開（show_in_rest=true）的分類法
  - 未指定 `type` 時，回傳所有公開分類法
  - 指定 `type` 時，僅回傳 `types` 包含該文章類型的分類法
  - 內建公開分類法包含 `category`（階層式）和 `post_tag`（非階層式）
  - 回傳格式為以 slug 為 key 的 JSON 物件（非陣列）
  - 篩選結果為空時回傳空物件

---

#### FilterTaxonomyResponseByContext
- **Actor**: TaxonomiesController
- **Aggregate**: Taxonomy
- **參數**: taxonomyData, context
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾每個分類法的回應欄位，僅回傳該 context 允許的欄位。
  - Why: 不同使用情境需要不同的欄位範圍，view 提供基礎欄位，edit 提供完整管理欄位，embed 僅提供精簡欄位。
  - When: 系統需依照請求的 context 決定分類法回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一
- 後置（狀態）:
  - `view` context 回傳：`name`、`slug`、`description`、`hierarchical`、`types`、`rest_base`、`rest_namespace`
  - `view` context 不包含：`capabilities`、`labels`、`show_cloud`、`visibility`
  - `edit` context 回傳所有欄位，包含：`name`、`slug`、`description`、`hierarchical`、`types`、`rest_base`、`rest_namespace`、`capabilities`、`labels`、`show_cloud`、`visibility`
  - `embed` context 僅回傳精簡欄位：`name`、`slug`、`rest_base`、`rest_namespace`
  - `embed` context 不包含：`description`、`hierarchical`、`types`、`capabilities`、`labels`、`show_cloud`、`visibility`

---

## Get Taxonomy 領域服務

> 描述父層 `GetTaxonomy` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### ResolveTaxonomyAccess
- **Actor**: TaxonomiesController
- **Aggregate**: Taxonomy
- **參數**: taxonomy_slug, requester_id（nullable）, requester_role（nullable）, context
- **Description**:
  - What: 系統驗證指定的分類法是否存在且為公開，並根據 context 判定存取權限。view 與 embed context 為公開；edit context 需已認證且對該 taxonomy 具備 assign_terms 能力。
  - Why: 需確保目標分類法存在且為公開可見，同時根據 context 控制存取權限。
  - When: 系統需判定某用戶是否有權以指定 context 存取特定分類法。

##### Rules
- 前置（狀態）:
  - 指定的分類法（`taxonomy_slug`）必須為已註冊且公開的分類法，否則操作失敗（taxonomy not found）
- 前置（參數）:
  - `taxonomy_slug` 為必填，不得為空字串
  - `context` 為 `edit` 時，`requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `context` 為 `edit` 時，`requester_role` 必須具備該 taxonomy 的 assign_terms 能力（Editor 以上），否則操作失敗（permission denied）
- 後置（狀態）:
  - 無

---

#### RetrieveTaxonomy
- **Actor**: TaxonomiesController
- **Aggregate**: Taxonomy
- **參數**: taxonomy_slug, context
- **Description**:
  - What: 系統取得指定分類法的完整資訊，並依 context 參數過濾回應欄位。
  - Why: 讓控制器能回傳特定分類法的詳細定義，包含階層式屬性、關聯文章類型等。
  - When: 系統需讀取特定分類法的詳細資訊。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - `view` context 回傳：`name`、`slug`、`description`、`hierarchical`、`types`、`rest_base`、`rest_namespace`
  - `edit` context 回傳所有欄位，額外包含：`capabilities`、`labels`、`show_cloud`、`visibility`
  - `embed` context 僅回傳：`name`、`slug`、`rest_base`、`rest_namespace`
  - `hierarchical` 欄位正確反映分類法的階層屬性（category 為 true，post_tag 為 false）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| ResolveListTaxonomiesVisibility | `taxonomies-list-taxonomies.feature` | GET `/wp/v2/taxonomies` |
| ApplyTaxonomyFilters | `taxonomies-list-taxonomies.feature` | GET `/wp/v2/taxonomies` |
| FilterTaxonomyResponseByContext | `taxonomies-list-taxonomies.feature` | GET `/wp/v2/taxonomies` |
| ResolveTaxonomyAccess | `taxonomies-get-taxonomy.feature` | GET `/wp/v2/taxonomies/{slug}` |
| RetrieveTaxonomy | `taxonomies-get-taxonomy.feature` | GET `/wp/v2/taxonomies/{slug}` |
