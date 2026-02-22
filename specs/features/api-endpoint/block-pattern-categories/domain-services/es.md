# Event Storming: Block Pattern Categories Domain Services

> 本 ES 探索的是 Block Pattern Categories 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/block-pattern-categories/` 下各 `.feature` 檔案。

---

## Actors

- **BlockPatternCategoriesController** [系統]: Block Pattern Categories REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### BlockPatternCategory
> 區塊模式分類，代表系統中已註冊的區塊模式分類項目。分類透過系統註冊機制管理，儲存於記憶體中的 registry，非持久化於資料庫。

| 屬性 | 說明 |
|------|------|
| `name` | 唯一識別名稱（如 `buttons`、`columns`），用於程式化引用 |
| `label` | 顯示標籤（如 `Buttons`、`Columns`），用於使用者介面呈現 |
| `description` | 描述文字（可選），說明該分類的用途 |

---

## List Block Pattern Categories 領域服務

> 描述父層 `ListBlockPatternCategories` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: BlockPatternCategoriesController
- **Aggregate**: BlockPatternCategory
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備查詢區塊模式分類列表的權限。需具備編輯文章的能力（Contributor 以上）。
  - Why: 區塊模式分類資訊用於編輯器中的區塊模式分類篩選，僅具備內容編輯權限的角色才需存取此資訊。
  - When: BlockPatternCategoriesController 收到查詢區塊模式分類列表的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上（Contributor、Author、Editor、Administrator），否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### RetrieveAllPatternCategories
- **Actor**: BlockPatternCategoriesController
- **Aggregate**: BlockPatternCategory
- **參數**: 無
- **Description**:
  - What: 系統從區塊模式分類 registry 中取得所有已註冊的分類，一次回傳全部。不支援分頁、篩選或排序參數。回傳順序依據註冊順序。
  - Why: 區塊模式分類為有限集合（通常不超過數十個），無需分頁機制。前端編輯器需要完整的分類清單以建構篩選介面。
  - When: 系統需取得所有已註冊的區塊模式分類清單。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳所有已註冊的區塊模式分類，每筆包含 `name`、`label`、`description` 欄位
  - `description` 為可選欄位，部分分類可能未提供描述
  - 若系統中無已註冊的區塊模式分類，回傳空陣列
  - 不支援分頁，一次回傳全部
  - 回傳順序依據分類的註冊順序

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckListPermissions + RetrieveAllPatternCategories | `block-pattern-categories-list-block-pattern-categories.feature` | GET `/wp/v2/block-patterns/categories` |
