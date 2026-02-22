> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 區塊模式 (Block Patterns) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-block-patterns-controller.php`

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_posts` | Contributor+ | 查詢區塊模式列表 |

> **關鍵**：此端點為唯讀。`permissions_check` 方法透過 `current_user_can('edit_posts')` 檢查權限。Subscriber 無此能力，被拒絕存取。

## 2. 各操作內部邏輯

### 2.1 ListBlockPatterns（列出所有區塊模式）

#### 權限檢查
- 呼叫 `current_user_can('edit_posts')`
- 未認證 → 401 `rest_cannot_view`
- Subscriber → 403 `rest_cannot_view`

#### 輸入驗證
- 無必填參數
- 不支援分頁參數（一次回傳全部）

#### 商業邏輯
1. **本地模式**：呼叫 `WP_Block_Patterns_Registry::get_instance()->get_all_registered()` 取得所有本地已註冊的區塊模式
2. **遠端模式**：同時從 WordPress.org 模式目錄抓取遠端模式
   - 呼叫 `_load_remote_block_patterns()` 或 `_load_remote_featured_patterns()`
   - 遠端模式以 transient 快取（`_site_transient_wp_remote_block_patterns`）
   - 快取過期時間預設為 1 天
   - 遠端模式會透過 `register_block_pattern()` 註冊為本地模式
3. 合併本地與遠端模式後回傳
4. 每個模式物件包含以下欄位：
   - `name`：唯一識別名稱（如 `core/query-standard`）
   - `title`：顯示標題
   - `content`：block markup 內容
   - `description`：描述文字
   - `viewport_width`：建議的預覽寬度
   - `inserter`：是否顯示在插入器中（boolean）
   - `categories`：所屬分類名稱陣列
   - `keywords`：搜尋關鍵字陣列
   - `block_types`：適用的區塊類型陣列
   - `post_types`：適用的文章類型陣列
   - `template_types`：適用的範本類型陣列
   - `source`：來源（`core`、`plugin`、`theme`、`pattern-directory/core`、`pattern-directory/theme`、`pattern-directory/featured`）

#### 副作用
- 首次請求時可能觸發對 WordPress.org API 的 HTTP 請求（抓取遠端模式）
- 將遠端模式快取為 WordPress transient

## 3. 回應格式

```json
[
  {
    "name": "core/query-standard",
    "title": "Standard",
    "content": "<!-- wp:query {\"queryId\":1} -->\n...",
    "description": "A standard layout for displaying posts.",
    "viewport_width": 1200,
    "inserter": true,
    "categories": ["query"],
    "keywords": ["posts", "loop"],
    "block_types": ["core/query"],
    "post_types": [],
    "template_types": [],
    "source": "core"
  }
]
```

> 回應為陣列格式，不含分頁標頭。

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 遠端模式 | Feature 未詳細描述遠端模式抓取機制 | 核心會自動從 WordPress.org 抓取並快取遠端模式，合併回傳 |
| source 欄位 | Feature 列出 source 欄位 | 核心的 source 值包含 `core`、`plugin`、`theme`、`pattern-directory/core`、`pattern-directory/theme`、`pattern-directory/featured` |
| 分頁 | Feature 未提及分頁 | 核心確實不支援分頁，一次回傳全部 |
| 篩選 | Feature 未提及篩選功能 | 核心端點本身不支援 category 或 keyword 篩選，由客戶端（編輯器）在前端篩選 |
| inserter 欄位 | Feature 有列出 inserter 欄位 | 核心的 `inserter` 控制是否在區塊插入器中顯示，`false` 的模式仍可透過 API 取得 |
| 快取機制 | Feature 未提及快取 | 核心使用 WordPress transient 快取遠端模式，預設 1 天過期 |
