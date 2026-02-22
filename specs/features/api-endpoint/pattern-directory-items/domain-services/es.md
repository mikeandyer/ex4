# Event Storming: Pattern Directory Items 領域服務

> 本 ES 探索的是 Pattern Directory Items 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/pattern-directory-items/` 下各 `.feature` 檔案。
> Pattern Directory Items 為唯讀端點，作為外部佈景模式目錄服務的代理，不直接寫入本地資料庫。

---

## Actors

- **PatternDirectoryController** [系統]: Pattern Directory Items REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### PatternDirectoryItem
> 佈景模式目錄項目，代表一個可用的區塊佈景模式。每個模式來自外部佈景模式目錄服務，包含模式的標題、內容（區塊標記語言）、分類、關鍵字等描述資訊。本系統僅作為代理查詢，不直接管理模式的生命週期。

| 屬性 | 說明 |
|------|------|
| `id` | 模式在本系統中的識別碼 |
| `pattern_id` | 模式在外部目錄服務中的原始 ID（整數） |
| `title` | 模式標題 |
| `content` | 區塊標記語言內容 |
| `categories` | 模式所屬的分類名稱陣列 |
| `keywords` | 模式的關鍵字名稱陣列 |
| `description` | 模式的文字描述 |
| `viewport_width` | 建議的預覽寬度（像素） |
| `block_types` | 適用的區塊類型陣列 |

---

## List Pattern Directory Items 領域服務

> 描述父層 `ListPatternDirectoryItems` Query 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckListPermissions
- **Actor**: PatternDirectoryController
- **Aggregate**: PatternDirectoryItem
- **參數**: `requester_id`, `requester_role`
- **Description**:
  - What: 系統驗證請求者是否具備搜尋佈景模式目錄的權限。需已認證且 `requester_role` 為 Contributor 以上。
  - Why: 佈景模式目錄搜尋需要具備編輯內容的基本權限，Subscriber 與匿名用戶不得存取。
  - When: PatternDirectoryController 收到搜尋佈景模式目錄的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Contributor 以上，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### FetchAndFilterPatterns
- **Actor**: PatternDirectoryController
- **Aggregate**: PatternDirectoryItem
- **參數**: `category`（nullable）, `keyword`（nullable）, `slug`（nullable）
- **Description**:
  - What: 系統從外部佈景模式目錄服務取得模式資料，並依指定的分類（category）、關鍵字（keyword）、slug 進行篩選。系統應使用快取機制減少對外部服務的請求頻率。
  - Why: 佈景模式資料來自外部服務，系統作為代理負責取得與篩選。快取機制可降低外部依賴的延遲與負載。
  - When: 系統需從外部佈景模式目錄服務取得並篩選模式資料。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `category` 為選填，提供時僅回傳該分類的模式
  - `keyword` 為選填，提供時僅回傳符合該關鍵字的模式
  - `slug` 為選填，提供時僅回傳符合指定 slug 的模式
- 後置（狀態）:
  - 指定 `category` 時，結果僅包含該分類下的模式
  - 指定 `keyword` 時，結果僅包含符合該關鍵字的模式
  - 指定 `slug` 時，結果僅包含指定 slug 的模式
  - 分類無符合結果時，回傳空列表
  - 關鍵字無符合結果時，回傳空列表
  - 外部目錄服務中無任何模式時，回傳空列表
  - 查詢結果應使用快取機制（預設快取有效期為 1 天）
  - 快取命中時，直接回傳快取結果，不發送外部請求
  - 每筆模式回傳完整欄位：id、pattern_id、title、content、categories、keywords、description、viewport_width、block_types

---

#### BuildPaginatedPatternResponse
- **Actor**: PatternDirectoryController
- **Aggregate**: PatternDirectoryItem
- **參數**: `pattern_items`, `page`, `per_page`, `offset`
- **Description**:
  - What: 系統對佈景模式集合執行分頁，並計算總筆數與總頁數。
  - Why: 佈景模式列表需支援分頁機制，提供總筆數與總頁數資訊以便前端導覽。
  - When: 系統需對佈景模式集合進行分頁組裝。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - `per_page` 預設為 10
  - `page` 預設為 1
  - 指定 `offset` 時，跳過前 N 筆後再依 `per_page` 取筆
  - 回應應包含符合條件的模式總筆數
  - 回應應包含總頁數（= ceil(total / per_page)）
  - 超出頁碼範圍時，回傳空列表
