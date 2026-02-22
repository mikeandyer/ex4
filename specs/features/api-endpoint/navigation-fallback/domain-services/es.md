# Event Storming: Navigation Fallback Domain Services

> 本 ES 探索的是 Navigation Fallback 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/navigation-fallback/` 下各 `.feature` 檔案。

---

## Actors

- **NavigationFallbackController** [系統]: Navigation Fallback REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。提供單一 GET 端點，用於取得最適合的備用導覽選單。此端點的特殊之處在於查詢操作可能產生資料寫入的副作用。

---

## Aggregates

### NavigationFallback
> 備用導覽選單的回應記錄。此 Aggregate 不直接持久化，而是引用 Navigation（wp_navigation）Aggregate 的資料。回應結構簡潔，僅包含導覽選單的 ID。

| 屬性 | 說明 |
|------|------|
| `id` | 備用導覽選單的 ID，對應一個已發布的 Navigation 記錄 |

---

## Get Navigation Fallback 領域服務

> 描述父層 `GetNavigationFallback` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckFallbackPermissions
- **Actor**: NavigationFallbackController
- **Aggregate**: NavigationFallback
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否同時具備建立導覽文章、編輯佈景主題選項、編輯導覽文章三項能力。實際上僅 Administrator 角色滿足所有條件。
  - Why: 此端點可能自動建立導覽選單（寫入操作），因此需要同時具備建立與編輯權限，權限要求比一般唯讀端點更嚴格。
  - When: NavigationFallbackController 收到取得備用導覽選單的請求並完成認證後，呼叫本服務驗證權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶，否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
  - 具體而言，請求者需同時具備：建立導覽文章的能力、編輯佈景主題選項的能力、編輯導覽文章的能力
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ResolveOrCreateFallbackNavigation
- **Actor**: NavigationFallbackController
- **Aggregate**: NavigationFallback
- **參數**: `requester_id`
- **Description**:
  - What: 系統查詢已發布的導覽選單，若存在則回傳最適合的一個；若系統中沒有已發布的導覽選單（僅有 draft 或完全沒有），則自動建立一個新的已發布導覽選單並回傳。這是一個查詢操作可能產生寫入副作用的特殊服務。
  - Why: 確保系統始終有一個可用的導覽選單，保證區塊編輯器中導覽功能的可用性。
  - When: 系統需確保至少有一個可用的已發布導覽選單。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 若系統中有一個或多個已發布的導覽選單，回傳最適合的一個（不產生寫入副作用）
  - 若系統中僅有 draft 狀態的導覽選單或完全沒有導覽選單，自動建立一個新的已發布導覽選單
  - 自動建立的導覽選單狀態設為已發布
  - 回傳的結果包含導覽選單的 `id` 欄位

---

#### FilterFallbackByContext
- **Actor**: NavigationFallbackController
- **Aggregate**: NavigationFallback
- **參數**: `fallbackData`, `context`
- **Description**:
  - What: 系統根據 context 參數（view / edit / embed）過濾回應欄位。由於回應結構簡潔（僅含 id），context 的實際影響有限。
  - Why: 維持與其他端點一致的 context 機制支援。
  - When: 系統需依照請求的 context 決定回應的欄位可見範圍。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `context` 必須為 `view`、`edit` 或 `embed` 之一
- 後置（狀態）:
  - 無狀態變更
  - 所有 context 均回傳 `id` 欄位

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckFallbackPermissions + ResolveOrCreateFallbackNavigation + FilterFallbackByContext | `navigation-fallback-get-fallback.feature` | GET `/wp/v2/navigation/fallback` |
