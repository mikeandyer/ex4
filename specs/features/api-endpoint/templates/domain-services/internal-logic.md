> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 範本 (Templates) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-templates-controller.php`

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_theme_options` | Administrator | 建立、更新、列表、查看範本 |
| `delete_templates`（custom post type cap） | Administrator | 刪除範本 |

> **關鍵**：範本操作需要 `edit_theme_options` 能力，在預設 WordPress 角色中僅 Administrator 擁有此能力。Editor 及以下角色均無法操作範本。

## 2. 各操作內部邏輯

### 2.1 CreateTemplate（建立範本）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`
- 未認證 → 401
- 非 Administrator → 403

#### 輸入驗證
- `slug`：**必填**，不可為空字串
- `title`：可選，範本標題
- `content`：可選，block markup 內容
- `description`：可選，範本描述
- `status`：可選，預設 `publish`。接受 `publish`、`draft`、`future`、`pending`、`private`
- `author`：可選，預設為當前用戶

#### 商業邏輯
1. **ID 生成**：範本 ID 格式為 `{theme}//{slug}`
   - `theme` 為當前啟用的佈景主題 slug（如 `twentytwentyfive`）
   - 例如：`twentytwentyfive//custom-page`
2. **唯一性檢查**：
   - 檢查是否已存在相同 `{theme}//{slug}` 的範本
   - 已存在 → 400 `rest_template_already_exists`
3. **資料庫建立**：
   - 呼叫 `wp_insert_post()` 建立 `post_type=wp_template` 的文章
   - `post_name`（slug）格式為 `{theme}//{slug}`（儲存時以此為唯一識別）
4. **欄位設定**：
   - `type` 固定為 `wp_template`
   - `source` 為 `custom`（資料庫自訂範本）
   - `is_custom` 為 `true`
   - `has_theme_file` 為 `false`（新建範本無對應主題檔案）
   - `wp_id` 為資料庫中的 post ID

#### 副作用
- 寫入 `wp_posts` 資料表（post_type = wp_template）
- 寫入 `wp_postmeta`（範本相關 meta）
- 觸發 `rest_after_insert_wp_template` action hook

### 2.2 UpdateTemplate（更新範本）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`
- 未認證 → 401；非 Administrator → 403

#### 輸入驗證
- 所有欄位皆為可選
- 驗證規則同 CreateTemplate

#### 商業邏輯
1. **來源判斷**：
   - 若範本來源為 `theme`（主題檔案）且資料庫中無自訂版本：
     - **自動建立資料庫副本**，將主題範本複製為資料庫記錄
     - 後續更新此資料庫副本
   - 若範本來源為 `custom`（已有資料庫記錄）：
     - 直接更新該資料庫記錄
2. 呼叫 `wp_update_post()` 更新
3. `modified` / `modified_gmt` 自動更新
4. 更新後 `source` 變為 `custom`（資料庫覆蓋主題）

#### 副作用
- 更新或新建 `wp_posts` 資料表記錄
- 觸發 `rest_after_insert_wp_template` action hook

### 2.3 DeleteTemplate（刪除範本）

#### 權限檢查
- 呼叫 `current_user_can('delete_post', $wp_id)` 或 `current_user_can('edit_theme_options')`
- 未認證 → 401；非 Administrator → 403

#### 輸入驗證
- `force`：可選，`true` 為永久刪除，未帶或 `false` 為移至回收桶
- 範本必須存在，否則 → 404

#### 商業邏輯
1. **自訂範本（source=custom，無主題檔案）**：
   - `force=false`（預設）：呼叫 `wp_trash_post()` 移至回收桶
   - `force=true`：呼叫 `wp_delete_post($wp_id, true)` 永久刪除資料庫記錄
2. **主題覆蓋範本（source=custom，有主題檔案）**：
   - 刪除資料庫中的自訂記錄後，**主題原始範本自動恢復**
   - 等同於「還原為主題預設」
3. **純主題範本（source=theme）**：
   - 資料庫中無記錄，無法刪除 → 回傳錯誤
4. 回傳被刪除範本的完整資訊，`deleted` 欄位設為 `true`

#### 副作用
- 從 `wp_posts` 資料表刪除或變更記錄
- 若為主題覆蓋，刪除後主題原始範本自動生效
- 觸發 `delete_post` / `wp_trash_post` action hook

### 2.4 GetTemplate（取得單一範本）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`

#### 輸入驗證
- `id`：路徑參數，格式為 `{theme}//{slug}`
- `context`：可選，`view`（預設）、`edit`、`embed`

#### 商業邏輯
1. 先從資料庫查詢是否有自訂版本
2. 若無資料庫記錄，再查詢主題檔案系統
3. 兩者皆無 → 404
4. **來源優先順序**：資料庫 > 主題檔案
5. 回傳合併後的範本資訊

#### 副作用
- 無（唯讀操作）

### 2.5 ListTemplates（範本列表）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`

#### 輸入驗證
- `context`：可選，`view`（預設）、`edit`、`embed`
- `wp_id`：可選，依資料庫 ID 篩選
- `area`：可選（僅 template parts）
- `post_type`：可選，依適用文章類型篩選

#### 商業邏輯
1. 從資料庫查詢所有 `post_type=wp_template` 的記錄
2. 從主題檔案系統掃描所有 `.html` 範本檔案
3. **合併邏輯**：
   - 資料庫記錄覆蓋同 slug 的主題檔案
   - 最終列表包含所有來源的範本（不重複）
4. 每個範本包含 `source` 欄位標明來源（`theme` 或 `custom`）
5. 支援分頁（`page`、`per_page`）

#### 副作用
- 無（唯讀操作）

## 3. 回應格式

### Context: view/edit
```json
{
  "id": "twentytwentyfive//index",
  "theme": "twentytwentyfive",
  "slug": "index",
  "source": "theme",
  "origin": "theme",
  "type": "wp_template",
  "description": "Displays posts on the homepage, or the latest posts if a static homepage is set.",
  "title": {"rendered": "Index", "raw": "Index"},
  "status": "publish",
  "wp_id": 0,
  "has_theme_file": true,
  "is_custom": false,
  "author": 0,
  "modified": "2026-01-15T10:00:00",
  "content": {
    "raw": "<!-- wp:template-part {\"slug\":\"header\"} /-->...",
    "rendered": "<header>...</header>...",
    "block_version": 1
  }
}
```

### Context: embed
僅包含：`id`、`slug`、`theme`、`type`、`title.rendered`

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 刪除行為 | Feature 中 DELETE 不帶 force 移至回收桶，force=true 永久刪除 | 核心行為與 Feature 一致。刪除主題覆蓋範本會恢復主題原始版本 |
| 雙重來源 | Feature 提到 theme + database 兩種來源 | 核心的合併邏輯確實如此：資料庫優先，主題為回退 |
| ID 格式 | Feature 描述為 `{theme}//{slug}` | 核心確實使用此格式作為範本的唯一識別 |
| 更新主題範本 | Feature 提到更新主題範本會建立資料庫副本 | 核心的 `update_item()` 確實會在必要時建立資料庫記錄覆蓋主題範本 |
| slug 唯一性 | Feature 中 slug 重複導致建立失敗 | 核心在建立前檢查 `{theme}//{slug}` 是否已存在，重複回傳 400 |
| wp_id 欄位 | Feature 列出 wp_id 欄位 | 核心中 `wp_id` 為資料庫 post ID，主題範本的 `wp_id` 為 0 |
