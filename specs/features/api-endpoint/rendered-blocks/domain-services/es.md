# Event Storming: Rendered Blocks Domain Services

> 本 ES 探索的是 Rendered Blocks 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/rendered-blocks/` 下各 `.feature` 檔案。

---

## Actors

- **BlockRendererController** [系統]: Block Renderer REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。本端點主要服務於區塊編輯器的伺服器端即時預覽功能。

---

## Aggregates

### BlockType

> 區塊類型定義，代表系統中已註冊的區塊種類。區塊分為動態區塊（具備伺服器端渲染能力）與靜態區塊（僅在客戶端渲染）。僅動態區塊可透過本端點進行伺服器端渲染。

| 屬性 | 說明 |
|------|------|
| `name` | 區塊名稱，格式為 `{namespace}/{block-name}`（如 `core/latest-posts`、`core/archives`） |
| `is_dynamic` | 是否為動態區塊（具備伺服器端渲染回呼函式） |
| `attributes_schema` | 區塊屬性的定義結構，包含各屬性的型別、預設值等 |

### RenderedBlock

> 渲染後的區塊輸出，為一次性的計算結果。不持久化於資料庫中，僅在請求時即時產生。

| 屬性 | 說明 |
|------|------|
| `rendered` | 渲染後的 HTML 字串，內容取決於區塊的渲染邏輯與當前系統狀態 |

---

## Render Block 領域服務

> 描述父層 `RenderBlock` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckRenderPermissions
- **Actor**: BlockRendererController
- **Aggregate**: BlockType
- **參數**: `requester_id`, `requester_role`, `post_id`（可選）
- **Description**:
  - What: 系統驗證請求者是否具備渲染區塊的權限。需具備編輯文章的能力（Contributor 以上）。若提供 `post_id`，額外驗證請求者對該特定文章的編輯權限。
  - Why: 區塊渲染端點主要服務於區塊編輯器，需確保請求者具備編輯能力以避免未授權的伺服器端渲染操作。
  - When: BlockRendererController 收到渲染區塊的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上（具備編輯文章的能力），否則操作失敗（permission denied）
  - 若提供 `post_id`，該文章必須存在，否則操作失敗（post not found）
  - 若提供 `post_id`，`requester_id` 必須具備編輯該文章的權限
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateBlockForRendering
- **Actor**: BlockRendererController
- **Aggregate**: BlockType
- **參數**: `block_name`, `attributes`（可選）
- **Description**:
  - What: 系統驗證指定的區塊是否可進行伺服器端渲染。檢查區塊名稱格式有效性、區塊是否已在系統中註冊、以及區塊是否為動態區塊（具備伺服器端渲染能力）。
  - Why: 僅動態區塊支援伺服器端渲染。靜態區塊（如 paragraph）僅在客戶端渲染，不具備伺服器端渲染回呼函式，需在渲染前驗證區塊的適格性。
  - When: 系統需驗證區塊是否可被伺服器端渲染。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `block_name` 必須符合 `{namespace}/{block-name}` 格式（包含 `/`，namespace 和 name 均不為空），否則操作失敗（invalid block name）
  - `block_name` 必須為系統中已註冊的區塊，否則操作失敗（block not found）
  - 區塊必須為動態區塊（具備伺服器端渲染能力），靜態區塊操作失敗（block is not dynamic）
  - `attributes` 若提供，須為合法的 JSON 物件，並符合區塊定義的屬性結構
- 後置（狀態）:
  - 無

---

#### ExecuteBlockRendering
- **Actor**: BlockRendererController
- **Aggregate**: RenderedBlock
- **參數**: `block_name`, `attributes`（可選）, `post_id`（可選）, `context`（可選，預設 `view`）
- **Description**:
  - What: 系統執行區塊的伺服器端渲染。若提供 `post_id`，先設定文章上下文（讓區塊渲染時可存取文章資料），然後呼叫區塊的渲染邏輯，將 `attributes`（合併預設值與用戶提供值）傳入渲染函式。渲染完成後回傳包含 `rendered` 欄位的 HTML 字串。此操作不寫入資料庫。
  - Why: 這是區塊渲染流程的核心執行步驟，讓區塊編輯器能即時預覽動態區塊的伺服器端渲染結果。
  - When: 系統需執行動態區塊的伺服器端渲染。

##### Rules
- 前置（狀態）:
  - 區塊必須已通過驗證（已註冊且為動態區塊）
- 前置（參數）:
  - `context` 若提供，必須為 `view` 或 `edit`
- 後置（狀態）:
  - 無持久化狀態變更（渲染為唯讀計算操作，不寫入資料庫）
  - 若提供 `post_id`，渲染過程中設定文章上下文，渲染完成後恢復
  - 未提供 `attributes` 時，使用區塊定義中的預設值
  - 提供 `attributes` 時，合併預設值與用戶提供值
  - 回傳結果僅包含 `rendered` 欄位，為 HTML 字串
  - `rendered` 的內容取決於區塊的渲染邏輯與當前系統狀態（如 `core/latest-posts` 會查詢最新文章產生 HTML）
  - 常見可渲染的動態區塊包含：`core/latest-posts`、`core/archives`、`core/categories`、`core/search`、`core/tag-cloud`、`core/calendar`、`core/rss` 等

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckRenderPermissions, ValidateBlockForRendering, ExecuteBlockRendering | `rendered-blocks-render-block.feature` | POST `/wp/v2/block-renderer/{name}` |
