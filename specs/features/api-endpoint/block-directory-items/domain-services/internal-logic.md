> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 區塊目錄項目 (Block Directory Items) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-block-directory-controller.php`

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `install_plugins` | Administrator | 搜尋區塊目錄 |

> **關鍵**：此端點需要 `install_plugins` 能力，在預設 WordPress 角色中僅 Administrator 擁有此能力。此限制源自搜尋結果的用途——搜尋到的區塊通常會被安裝為外掛。

## 2. 各操作內部邏輯

### 2.1 SearchBlockDirectoryItems（搜尋區塊目錄）

#### 權限檢查
- 呼叫 `current_user_can('install_plugins')`
- 未認證 → 401 `rest_block_directory_cannot_view`
- 非 Administrator → 403 `rest_block_directory_cannot_view`

#### 輸入驗證
- `term`：**必填**，搜尋關鍵字字串，不可為空
- `page`：可選，預設 1，最小 1
- `per_page`：可選，預設 10，最小 1，最大 100
- `context`：可選，預設 `view`

#### 商業邏輯
1. 呼叫 WordPress.org 外掛 API（`plugins_api()`），參數如下：
   - `action`：`query_plugins`
   - `browse`：`block-directory`
   - `search`：用戶提供的 `term` 值
   - `page`：分頁頁碼
   - `per_page`：每頁筆數
2. `plugins_api()` 內部發送 HTTP POST 請求至 `https://api.wordpress.org/plugins/info/1.2/`
3. WordPress.org API 回傳包含區塊的外掛清單
4. 對每個外掛結果進行欄位映射：
   - `name`：從外掛的 `blocks` 欄位提取區塊名稱
   - `title`：外掛標題
   - `description`：外掛描述
   - `id`：外掛 slug
   - `rating`：評分（0-100）
   - `rating_count`：評分次數
   - `active_installs`：活躍安裝數
   - `author_block_rating`：作者的區塊平均評分
   - `author_block_count`：作者的區塊總數
   - `author`：作者名稱
   - `icon`：圖示 URL
   - `last_updated`：最後更新日期
   - `humanized_updated`：人類可讀的更新時間
5. 分頁資訊透過 HTTP 回應標頭回傳（`X-WP-Total`、`X-WP-TotalPages`）

#### 副作用
- 發送 HTTP 請求至 WordPress.org API（外部網路呼叫）
- 不寫入本地資料庫
- 不快取搜尋結果（每次搜尋均發送新請求）

## 3. 回應格式

```json
[
  {
    "name": "developer/custom-block",
    "title": "Custom Block Plugin",
    "description": "A custom block for WordPress.",
    "id": "custom-block-plugin",
    "rating": 92,
    "rating_count": 15,
    "active_installs": 5000,
    "author_block_rating": 88,
    "author_block_count": 3,
    "author": "Developer Name",
    "icon": "https://ps.w.org/custom-block-plugin/assets/icon-256x256.png",
    "last_updated": "2026-01-10T12:00:00",
    "humanized_updated": "1 month ago"
  }
]
```

> 回應為陣列格式，包含分頁標頭 `X-WP-Total` 和 `X-WP-TotalPages`。

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 權限 | Feature 正確描述僅 Administrator 可搜尋 | 與核心一致，`install_plugins` 能力 |
| term 必填 | Feature 正確描述 term 為必填 | 核心的 schema 中 term 標記為 required |
| 分頁 | Feature 描述支援分頁 | 核心透過 `plugins_api()` 支援分頁，由 WordPress.org API 處理 |
| 快取 | Feature 未提及快取 | 核心不快取搜尋結果，但 `plugins_api()` 可能受 WordPress.org 端的快取影響 |
| 回傳欄位 | Feature 列出的欄位清單 | 核心的欄位映射與 Feature 一致，但實際值來自 WordPress.org API |
