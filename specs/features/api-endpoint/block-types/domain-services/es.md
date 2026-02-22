# Event Storming: Block Types Domain Services

> 本 ES 探索的是 Block Types 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/block-types/` 下各 `.feature` 檔案。

---

## Actors

- **BlockTypesController** [系統]: Block Types REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### BlockType
> 區塊類型，代表系統中已註冊的區塊類型定義。每個區塊類型描述一種可在編輯器中使用的區塊，包含其屬性定義、支援功能、樣式、變體等完整元資料。區塊類型透過系統註冊機制管理，儲存於記憶體中的 registry。

| 屬性 | 說明 |
|------|------|
| `api_version` | API 版本號（如 3） |
| `name` | 區塊類型的唯一識別名稱（namespace/name 格式，如 `core/paragraph`） |
| `title` | 顯示標題（如 `Paragraph`） |
| `description` | 描述文字 |
| `icon` | 圖示名稱或 SVG |
| `category` | 所屬分類（如 `text`、`media`、`design`、`widgets`、`embed`） |
| `keywords` | 搜尋關鍵字陣列 |
| `parent` | 父區塊限制陣列（如 `["core/columns"]`），null 表示無限制 |
| `ancestor` | 祖先區塊限制陣列，null 表示無限制 |
| `allowed_blocks` | 允許的子區塊陣列 |
| `provides_context` | 提供給子區塊的 context 鍵值對 |
| `uses_context` | 使用的父區塊 context 鍵陣列 |
| `selectors` | CSS 選擇器映射 |
| `supports` | 支援的功能（如 color、typography、align 等） |
| `styles` | 區塊樣式陣列 |
| `textdomain` | 文字網域（用於國際化） |
| `attributes` | 區塊屬性定義（鍵值對，定義每個屬性的 type、source、default 等） |
| `example` | 範例資料（用於預覽） |
| `editor_script_handles` | 編輯器腳本 handle 陣列 |
| `script_handles` | 前端腳本 handle 陣列 |
| `view_script_handles` | 檢視腳本 handle 陣列 |
| `editor_style_handles` | 編輯器樣式 handle 陣列 |
| `style_handles` | 前端樣式 handle 陣列 |
| `view_style_handles` | 檢視樣式 handle 陣列 |
| `variations` | 區塊變體陣列 |
| `block_hooks` | 區塊掛鉤映射 |
| `is_dynamic` | 是否為動態區塊（boolean），動態區塊在伺服器端渲染輸出 |

---

## List Block Types 領域服務

> 描述父層 `ListBlockTypes` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: BlockTypesController
- **Aggregate**: BlockType
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否已認證。此端點要求用戶已認證，所有已認證用戶均可查詢區塊類型列表。
  - Why: 區塊類型資訊為系統公開的元資料，但仍需認證以防止匿名存取。
  - When: BlockTypesController 收到查詢區塊類型列表的請求後，呼叫本服務驗證請求者的認證狀態。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ApplyNamespaceFilter
- **Actor**: BlockTypesController
- **Aggregate**: BlockType
- **參數**: `namespace`（可選）
- **Description**:
  - What: 系統從區塊類型 registry 中取得所有已註冊的區塊類型，若提供 `namespace` 參數則僅回傳該命名空間下的區塊類型。不支援分頁（一次回傳全部）。
  - Why: 區塊類型可能來自不同命名空間（如 `core`、第三方外掛），篩選功能讓客戶端能按命名空間取得特定來源的區塊類型。
  - When: 系統需從 registry 取得區塊類型並套用命名空間篩選。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `namespace` 若提供，必須為字串
- 後置（狀態）:
  - 未提供 `namespace` 時，回傳所有已註冊的區塊類型
  - 提供 `namespace` 時，僅回傳該命名空間下的區塊類型
  - 若命名空間下無任何區塊類型，回傳空陣列
  - 不支援分頁，一次回傳全部

---

#### FilterListByContext
- **Actor**: BlockTypesController
- **Aggregate**: BlockType
- **參數**: `block_types`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）對每個區塊類型的回應欄位進行過濾。
  - Why: 不同使用情境需要不同的欄位範圍：view/edit 回傳完整欄位，embed 僅回傳精簡欄位以減少回應大小。
  - When: 系統需依照請求的 context 決定區塊類型列表中每筆記錄的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 view、edit 或 embed 之一；預設為 view
- 後置（狀態）:
  - view context（預設）：回傳完整欄位，包含 api_version、name、title、description、icon、category、keywords、parent、ancestor、allowed_blocks、provides_context、uses_context、selectors、supports、styles、textdomain、attributes、is_dynamic 等
  - edit context：回傳所有欄位，包含 view 的全部欄位外加 editor_script_handles、script_handles、view_script_handles、editor_style_handles、style_handles、view_style_handles、variations、block_hooks、example、provides_context、uses_context 等
  - embed context：僅回傳精簡欄位（api_version、title、name）；不含 description、attributes、supports、category、is_dynamic 等

---

## Get Block Type 領域服務

> 描述父層 `GetBlockType` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckGetPermissions
- **Actor**: BlockTypesController
- **Aggregate**: BlockType
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否已認證。與列表操作相同，所有已認證用戶均可取得區塊類型詳情。
  - Why: 區塊類型資訊為系統公開的元資料，但仍需認證以防止匿名存取。
  - When: BlockTypesController 收到取得單一區塊類型的請求後，呼叫本服務驗證請求者的認證狀態。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveBlockType
- **Actor**: BlockTypesController
- **Aggregate**: BlockType
- **參數**: `block_name`, `context`
- **Description**:
  - What: 系統根據完整的區塊名稱（namespace/name 格式）從 registry 中查詢指定的區塊類型。若區塊類型存在，依 context 參數過濾回應欄位後回傳完整的區塊類型元資料。若不存在則視為資源不存在。亦支援依命名空間查詢該命名空間下所有區塊類型。
  - Why: 提供取得特定區塊類型完整定義的能力，包含屬性定義、支援功能、樣式、變體等，讓編輯器能正確渲染與操作該區塊。
  - When: 系統需取得指定區塊類型的完整元資料。

##### Rules
- 前置（狀態）:
  - 以 namespace/name 格式查詢時，區塊類型必須已註冊於 registry 中，否則操作失敗（block type not found）
  - 以命名空間查詢時，該命名空間下必須有已註冊的區塊類型，否則操作失敗（namespace not found）
- 前置（參數）:
  - `block_name` 為必填（namespace/name 格式，如 `core/paragraph`）
  - `context` 若提供，必須為 view、edit 或 embed 之一；預設為 view
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - view context（預設）：回傳完整欄位，包含 api_version、name、title、description、icon、category、keywords、parent、ancestor、attributes、supports、is_dynamic、textdomain 等
  - edit context：回傳所有欄位，包含 view 的全部欄位外加 provides_context、uses_context、editor_script_handles、script_handles、view_script_handles、editor_style_handles、style_handles、view_style_handles、styles、variations、parent、ancestor、keywords、example、textdomain、block_hooks 等
  - embed context：僅回傳精簡欄位（api_version、title、name）；不含 description、attributes、supports、category、is_dynamic 等
  - 回傳的 `attributes` 包含每個屬性的完整定義（type、source、default 等）
  - 回傳的 `supports` 描述區塊支援的功能（如 color、typography、align 等）
  - 回傳的 `variations` 包含區塊的所有變體資訊
  - 回傳的 `parent` 為 null 表示無父區塊限制，否則為允許的父區塊名稱陣列
  - `is_dynamic` 正確反映區塊是否為動態渲染

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckListPermissions + ApplyNamespaceFilter + FilterListByContext | `block-types-list-block-types.feature` | GET `/wp/v2/block-types` |
| CheckGetPermissions + ResolveBlockType | `block-types-get-block-type.feature` | GET `/wp/v2/block-types/{namespace}/{name}` |
