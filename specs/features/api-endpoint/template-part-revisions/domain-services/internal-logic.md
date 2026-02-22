> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 模板組件修訂版本 (Template Part Revisions) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-template-revisions-controller.php`
> 繼承：`WP_REST_Revisions_Controller`
> 與範本修訂版本共用同一個 Controller，但針對 `wp_template_part` 文章類型

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_theme_options` | Administrator | 列表、查看、刪除模板組件修訂版本 |

> **關鍵**：與範本修訂版本完全一致，需要 `edit_theme_options` 能力，僅 Administrator 可操作。

## 2. 各操作內部邏輯

### 2.1 ListTemplatePartRevisions（列出模板組件修訂版本）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`
- 未認證 → 401
- 非 Administrator → 403（包含 Editor、Author、Contributor、Subscriber）

#### 輸入驗證
- 父模板組件 ID（路徑參數）：格式為 `{theme}//{slug}`，必須為已存在的模板組件
- `page`：可選，預設 1，最小 1
- `per_page`：可選，預設 10，最小 1，最大 100
- `context`：可選，`view`（預設）、`edit`、`embed`
- `offset`：可選，偏移量
- `order`：可選，`asc` 或 `desc`（預設 `desc`）
- `orderby`：可選，`date`、`id`、`include`、`relevance`、`slug`

#### 商業邏輯
1. **父模板組件解析**：
   - 從路徑參數解析 `{theme}//{slug}`
   - 查詢資料庫中是否有 `post_type=wp_template_part` 的自訂版本
   - 若無自訂版本，查詢主題檔案中的模板組件
   - 父模板組件不存在 → 404 `rest_template_not_found`（Feature 中為 `template part not found`）
2. **取得 wp_id**：
   - 模板組件的修訂版本以 `wp_posts.post_parent` 關聯
   - 若模板組件僅存在於主題檔案（無 `wp_id`），無修訂版本，回傳空陣列
3. **查詢修訂版本**：
   - 透過 `WP_Query` 查詢 `post_type=revision` 且 `post_parent=$wp_id`
   - 預設依 `date` 降序排列（最新的在前）
4. **分頁處理**：
   - 回應標頭包含 `X-WP-Total` 和 `X-WP-TotalPages`
   - `per_page` 超過 100 → 400

#### 副作用
- 無（唯讀操作）

### 2.2 GetTemplatePartRevision（取得單一修訂版本）

#### 權限檢查
- 同 ListTemplatePartRevisions

#### 輸入驗證
- 父模板組件 ID：路徑參數，格式為 `{theme}//{slug}`
- 修訂版本 ID：路徑參數，整數
- `context`：可選，`view`（預設）、`edit`、`embed`

#### 商業邏輯
1. 解析父模板組件並取得 `wp_id`
2. 透過 `get_post()` 取得修訂版本記錄
3. 驗證修訂版本的 `post_parent` 匹配父模板組件的 `wp_id`
4. 不匹配或不存在 → 404

#### 副作用
- 無（唯讀操作）

### 2.3 DeleteTemplatePartRevision（刪除修訂版本）

#### 權限檢查
- 呼叫 `current_user_can('delete_post', $revision_id)` 或 `current_user_can('edit_theme_options')`
- 未認證 → 401；非 Administrator → 403

#### 輸入驗證
- 父模板組件 ID：路徑參數
- 修訂版本 ID：路徑參數
- `force`：必須為 `true`（修訂版本不支援回收桶機制）
  - 未帶 `force=true` → 400 `rest_trash_not_supported`

#### 商業邏輯
1. 解析父模板組件並取得 `wp_id`
2. 驗證修訂版本存在且屬於該父模板組件
3. 呼叫 `wp_delete_post_revision($revision_id)` 永久刪除
4. 回傳被刪除修訂版本的完整資訊

#### 副作用
- 從 `wp_posts` 資料表永久刪除修訂版本記錄
- 觸發 `wp_delete_post_revision` action hook

## 3. 回應格式

### Context: view/edit
```json
{
  "id": 789,
  "parent": 456,
  "author": 1,
  "date": "2026-01-15T10:00:00",
  "date_gmt": "2026-01-15T02:00:00",
  "modified": "2026-01-15T10:00:00",
  "modified_gmt": "2026-01-15T02:00:00",
  "slug": "456-revision-v1",
  "guid": {"rendered": "https://example.com/?p=789"},
  "title": {"rendered": "Header v2", "raw": "Header v2"},
  "content": {
    "rendered": "<header>...</header>...",
    "raw": "<!-- wp:site-title /-->..."
  }
}
```

### Context: embed
僅包含：`id`、`parent`、`author`、`date`

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 錯誤訊息 | Feature 使用 `template part not found` | 核心可能回傳 `rest_post_invalid_parent`（HTTP 404） |
| 共用 Controller | Feature 未提及 | 與範本修訂版本共用同一個 `WP_REST_Template_Revisions_Controller`，差異在於父文章的 `post_type` |
| 刪除必須 force=true | Feature 正確描述 | 核心中修訂版本不支援 trash |
| 預設排序 | Feature 描述依日期降序 | 與核心一致 |
| per_page 上限 | Feature 描述最大 100 | 與核心一致 |
| 父模板組件驗證 | Feature 描述父模板組件不存在回傳 404 | 核心確實驗證父模板組件存在性，並檢查 `post_type=wp_template_part` |
