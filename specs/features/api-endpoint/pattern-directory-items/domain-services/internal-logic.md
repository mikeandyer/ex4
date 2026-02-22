> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 佈景模式目錄項目 (Pattern Directory Items) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-pattern-directory-controller.php`

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| （由 filter 控制） | 預設 Contributor+ | 搜尋佈景模式目錄 |

> **關鍵**：此端點的權限檢查透過 `rest_pattern_directory_permissions_check` filter 控制。預設實作檢查 `current_user_can('edit_posts')`，因此 Contributor 以上可存取。但此 filter 允許外掛或主題自訂權限邏輯。

## 2. 各操作內部邏輯

### 2.1 ListPatternDirectoryItems（搜尋佈景模式目錄）

#### 權限檢查
- 應用 `rest_pattern_directory_permissions_check` filter
- 預設檢查 `current_user_can('edit_posts')`
- 未認證 → 401
- Subscriber → 403

#### 輸入驗證
- `category`：可選，依分類 ID 篩選
- `keyword`：可選，依關鍵字 ID 篩選
- `slug`：可選，依 slug 陣列精確查詢
- `page`：可選，預設 1
- `per_page`：可選，預設 100
- `offset`：可選，偏移量
- `order`：可選，`asc` 或 `desc`（預設 `desc`）
- `orderby`：可選，`author`、`date`、`id`、`include`、`modified`、`slug`、`title`、`favorite_count`

#### 商業邏輯
1. **快取檢查**：先查詢 WordPress transient 快取
   - transient key 基於請求參數生成（含 locale、WordPress 版本、查詢參數等）
   - 快取存在且未過期 → 直接回傳快取結果
2. **遠端請求**：快取未命中時，發送 HTTP GET 請求至 `https://api.wordpress.org/patterns/1.0/`
   - 傳遞查詢參數：`locale`、`wp-version`、`pattern-categories`、`pattern-keywords`、`slug`、`offset`、`order`、`orderby`、`per_page`、`page`
3. **回應處理**：
   - 解析 WordPress.org API 回傳的 JSON 陣列
   - 對每個模式進行欄位映射：
     - `id`：模式 ID
     - `title`：模式標題（經 HTML 解碼）
     - `content`：block markup 內容
     - `categories`：分類名稱陣列
     - `keywords`：關鍵字名稱陣列
     - `description`：描述文字
     - `viewport_width`：建議預覽寬度
     - `block_types`：適用的區塊類型
     - `source`：固定為 `pattern-directory`
4. **快取儲存**：將結果儲存為 transient，預設過期時間為 1 天（`DAY_IN_SECONDS`）

#### 副作用
- 可能發送 HTTP 請求至 WordPress.org API（外部網路呼叫）
- 將結果快取為 WordPress transient
- 不寫入本地文章或 meta 資料

## 3. 回應格式

```json
[
  {
    "id": 12345,
    "title": "Hero Section",
    "content": "<!-- wp:cover {\"align\":\"full\"} -->\n...",
    "categories": ["featured", "header"],
    "keywords": ["hero", "banner"],
    "description": "A hero section with a full-width cover image.",
    "viewport_width": 1200,
    "block_types": ["core/cover"],
    "source": "pattern-directory"
  }
]
```

> 回應為陣列格式，包含分頁標頭。

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 權限 | Feature 描述為公開端點（受 filter 控制） | 核心預設需要 `edit_posts` 能力（Contributor+），但可透過 filter 變更 |
| category/keyword 參數 | Feature 中為名稱字串 | 核心中 `category` 和 `keyword` 實際為 WordPress.org API 的 ID（整數），非名稱字串 |
| slug 參數 | Feature 列出 slug 參數 | 核心支援 `slug` 參數進行精確查詢 |
| 分頁 | Feature 描述支援分頁 | 核心預設 `per_page=100`，分頁由 WordPress.org API 處理 |
| 快取 | Feature 提到快取為 transient（1 天） | 核心使用 transient 快取，key 包含 locale、WP 版本、查詢參數的 SHA256 雜湊 |
| source 欄位 | Feature 列出 source 欄位 | 核心固定回傳 `pattern-directory` |
| pattern_id 欄位 | Feature 使用 pattern_id | 核心中此欄位名稱為 `id`（整數型別） |
