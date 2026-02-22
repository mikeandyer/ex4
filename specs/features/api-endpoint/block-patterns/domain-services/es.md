# Event Storming: Block Patterns Domain Services

> 本 ES 探索的是 Block Patterns 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/block-patterns/` 下各 `.feature` 檔案。

---

## Actors

- **BlockPatternsController** [系統]: Block Patterns REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### BlockPattern
> 區塊模式，代表系統中已註冊的預設版面配置範本。區塊模式包含本地註冊的模式與從遠端模式目錄載入並快取的模式。每個模式包含可直接插入編輯器的區塊標記（block markup）。

| 屬性 | 說明 |
|------|------|
| `name` | 唯一識別名稱（如 `core/query-standard`），namespace/name 格式 |
| `title` | 顯示標題 |
| `description` | 描述文字 |
| `content` | 區塊標記內容（block markup），可直接插入編輯器 |
| `viewport_width` | 建議的預覽寬度（像素） |
| `inserter` | 是否顯示在區塊插入器中（boolean）；為 false 的模式仍可透過 API 取得 |
| `categories` | 所屬分類名稱陣列（如 `["query", "posts"]`） |
| `keywords` | 搜尋關鍵字陣列（如 `["posts", "loop"]`） |
| `block_types` | 適用的區塊類型陣列 |
| `post_types` | 適用的文章類型陣列 |
| `template_types` | 適用的範本類型陣列 |
| `source` | 來源（`core`、`plugin`、`theme`、`pattern-directory/core`、`pattern-directory/theme`、`pattern-directory/featured`） |

---

## List Block Patterns 領域服務

> 描述父層 `ListBlockPatterns` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: BlockPatternsController
- **Aggregate**: BlockPattern
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢區塊模式列表的權限。需具備編輯文章的能力（Contributor 以上）。
  - Why: 區塊模式資訊用於編輯器中快速插入預設版面配置，僅具備內容編輯權限的角色才需存取此資訊。
  - When: BlockPatternsController 收到查詢區塊模式列表的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上（Contributor、Author、Editor、Administrator），否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### LoadRemotePatterns
- **Actor**: BlockPatternsController
- **Aggregate**: BlockPattern
- **參數**: 無
- **Description**:
  - What: 系統從遠端模式目錄載入區塊模式，並將其快取至本地。快取過期時間預設為 1 天。遠端模式載入後透過註冊機制合併至本地模式集合中。
  - Why: 區塊模式來源包含本地註冊與遠端目錄兩部分，系統需自動載入遠端模式以提供完整的模式清單。快取機制避免每次請求都發送外部網路呼叫。
  - When: 系統需確保遠端區塊模式已載入並快取，以便合併回傳完整模式清單。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 若快取有效（未過期），直接使用快取中的遠端模式，不發送外部請求
  - 若快取過期或不存在，向遠端模式目錄發送請求載入模式
  - 遠端模式載入後以快取形式儲存，預設過期時間為 1 天
  - 遠端模式透過註冊機制合併至本地模式集合

---

#### RetrieveAllPatterns
- **Actor**: BlockPatternsController
- **Aggregate**: BlockPattern
- **參數**: 無
- **Description**:
  - What: 系統從區塊模式 registry 中取得所有已註冊的區塊模式（包含本地與遠端模式），一次回傳全部。不支援分頁或伺服器端篩選。
  - Why: 區塊模式清單需同時包含本地與遠端來源的模式，讓前端編輯器能展示完整的可用模式。篩選（如依分類或關鍵字）由前端客戶端處理。
  - When: 系統需取得所有已註冊的區塊模式清單。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳所有已註冊的區塊模式，每筆包含 `name`、`title`、`description`、`content`、`viewport_width`、`inserter`、`categories`、`keywords`、`block_types`、`post_types`、`template_types`、`source` 欄位
  - `content` 包含區塊標記，不為空
  - `inserter` 為 false 的模式仍包含在回傳結果中
  - 若系統中無已註冊的區塊模式，回傳空陣列
  - 不支援分頁，一次回傳全部
  - 不支援伺服器端的分類或關鍵字篩選

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckListPermissions + LoadRemotePatterns + RetrieveAllPatterns | `block-patterns-list-block-patterns.feature` | GET `/wp/v2/block-patterns/patterns` |
