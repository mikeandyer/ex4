# Event Storming: Font Collections Domain Services

> 本 ES 探索的是 Font Collections 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/font-collections/` 下各 `.feature` 檔案。

---

## Actors

- **FontCollectionsController** [系統]: Font Collections REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### FontCollection

> 字型集合記錄，為**唯讀**資源。字型集合透過系統配置註冊（非資料庫持久化），每筆記錄代表一組可供安裝的字型資源庫。集合包含字型家族列表與分類標籤，用於前端字型瀏覽與篩選。不支援透過 API 建立、更新或刪除。

| 屬性 | 說明 |
|------|------|
| `slug` | 字型集合唯一識別碼（字串格式），在註冊時指定 |
| `name` | 字型集合名稱，用於顯示 |
| `description` | 字型集合描述，說明集合用途或來源 |
| `font_families` | 集合中的字型家族列表，每項包含 name、fontFamily、slug、category 等屬性 |
| `categories` | 字型分類標籤列表，每項包含 slug 與 name，用於前端篩選 |

---

## Commands

### ListFontCollections

- **Actor**: FontCollectionsController
- **Aggregate**: FontCollection
- **參數**: `requester_id`, `requester_role`, `page`（可選，預設 1）, `per_page`（可選，預設 10）
- **Description**:
  - What: 查詢所有已註冊的字型集合列表，支援分頁。字型集合存在於系統配置中（非資料庫），使用記憶體內分頁機制。
  - Why: 讓管理員能瀏覽系統中可用的字型資源庫，以便選擇與安裝字型。
  - When: FontCollectionsController 收到查詢字型集合列表的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - `requester_role` 必須為 Administrator（具備佈景主題選項編輯能力）；Subscriber、Contributor、Author、Editor 均無權限，拒絕並回傳「permission denied」
- 前置（參數）:
  - `page` 若提供，必須為正整數；預設為 1
  - `per_page` 若提供，必須為正整數；預設為 10
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 從已註冊的字型集合中進行記憶體內分頁，回傳指定頁面的結果
  - 若無已註冊的字型集合，回傳空陣列
  - 回傳結果包含 `total`（已註冊字型集合的總數）與 `total_pages`（總頁數）
  - 每筆記錄包含 `slug`、`name`、`description`、`font_families`、`categories` 欄位

---

### GetFontCollection

- **Actor**: FontCollectionsController
- **Aggregate**: FontCollection
- **參數**: `requester_id`, `requester_role`, `slug`, `context`（可選，預設 `view`）
- **Description**:
  - What: 透過 slug 查詢特定字型集合的完整詳細資訊，包含字型家族列表與分類標籤。
  - Why: 讓管理員能查看特定字型集合中可安裝的字型家族與分類，以便篩選與安裝。
  - When: FontCollectionsController 收到查詢單一字型集合的 HTTP 請求並完成認證後，呼叫本服務。

#### Rules

- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務）
  - `requester_role` 必須為 Administrator（具備佈景主題選項編輯能力）；Subscriber、Contributor、Author、Editor 均無權限，拒絕並回傳「permission denied」
  - 指定的字型集合（`slug`）必須為已註冊的字型集合，否則視為資源不存在，回傳「font collection not found」
- 前置（參數）:
  - `slug` 為必填
  - `context` 若提供，必須為有效值；預設為 `view`
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳欄位：`slug`、`name`、`description`、`font_families`、`categories`
  - `font_families` 包含各字型的詳細設定（name、fontFamily、slug、category）
  - `categories` 包含字型分類標籤（slug、name），用於前端篩選

---

### RejectUnsupportedOperation

- **Actor**: FontCollectionsController
- **Aggregate**: FontCollection
- **參數**: `requester_id`, `requester_role`, `operation`
- **Description**:
  - What: 當收到建立、更新或刪除字型集合的請求時，拒絕操作。字型集合為唯讀端點，僅支援 List 與 Get 操作。
  - Why: 字型集合透過系統配置註冊，不支援透過 API 進行變更。需明確告知請求者該操作不被允許。
  - When: FontCollectionsController 收到建立、更新或刪除字型集合的 HTTP 請求時，呼叫本服務。

#### Rules

- 前置（狀態）:
  - 無論請求者身份或角色，建立、更新、刪除操作一律不被支援
- 後置（狀態）:
  - 操作失敗，回傳「method not allowed」
  - 無任何狀態變更

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| ListFontCollections | `font-collections-list-font-collections.feature` | GET `/wp/v2/font-collections` |
| GetFontCollection | `font-collections-get-font-collection.feature` | GET `/wp/v2/font-collections/{slug}` |
| RejectUnsupportedOperation | `font-collections-list-font-collections.feature`（唯讀測試） | POST / PUT / PATCH / DELETE `/wp/v2/font-collections` |
