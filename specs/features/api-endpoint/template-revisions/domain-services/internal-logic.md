> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 範本修訂版本 (Template Revisions) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-template-revisions-controller.php`
> 繼承：`WP_REST_Revisions_Controller`

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_theme_options` | Administrator | 列表、查看、刪除範本修訂版本 |

> **關鍵**：範本修訂版本的權限與範本本身一致，需要 `edit_theme_options` 能力。僅 Administrator 可操作。

## 2. 各操作內部邏輯

### 2.1 ListTemplateRevisions（列出範本修訂版本）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`
- 未認證 → 401
- 非 Administrator → 403

#### 輸入驗證
- 父範本 ID（路徑參數）：格式為 `{theme}//{slug}`，必須為已存在的範本
- `page`：可選，預設 1，最小 1
- `per_page`：可選，預設 10，最小 1，最大 100
- `context`：可選，`view`（預設）、`edit`、`embed`
- `offset`：可選，偏移量
- `order`：可選，`asc` 或 `desc`（預設 `desc`）
- `orderby`：可選，`date`、`id`、`include`、`relevance`、`slug`

#### 商業邏輯
1. **父範本解析**：
   - 從路徑參數解析 `{theme}//{slug}`
   - 先查詢資料庫中是否有此範本的自訂版本
   - 若無自訂版本，查詢主題檔案
   - 父範本不存在 → 404 `rest_template_not_found`
2. **取得 wp_id**：
   - 範本的修訂版本以 `wp_posts.post_parent` 關聯
   - 若範本僅存在於主題檔案（無 `wp_id`），則無修訂版本，回傳空陣列
3. **查詢修訂版本**：
   - 透過 `WP_Query` 查詢 `post_type=revision` 且 `post_parent=$wp_id`
   - 預設依 `date` 降序排列（最新的在前）
4. **分頁處理**：
   - 回應標頭包含 `X-WP-Total`（總數）和 `X-WP-TotalPages`（總頁數）
   - `per_page` 超過 100 → 400 `per_page must not exceed 100`

#### 副作用
- 無（唯讀操作）

### 2.2 GetTemplateRevision（取得單一修訂版本）

#### 權限檢查
- 同 ListTemplateRevisions

#### 輸入驗證
- 父範本 ID：路徑參數，格式為 `{theme}//{slug}`
- 修訂版本 ID：路徑參數，整數
- `context`：可選，`view`（預設）、`edit`、`embed`

#### 商業邏輯
1. 解析父範本並取得 `wp_id`
2. 透過 `get_post()` 取得修訂版本記錄
3. 驗證修訂版本的 `post_parent` 是否匹配父範本的 `wp_id`
4. 不匹配或不存在 → 404

#### 副作用
- 無（唯讀操作）

### 2.3 DeleteTemplateRevision（刪除修訂版本）

#### 權限檢查
- 呼叫 `current_user_can('delete_post', $revision_id)` 或 `current_user_can('edit_theme_options')`
- 未認證 → 401；非 Administrator → 403

#### 輸入驗證
- 父範本 ID：路徑參數
- 修訂版本 ID：路徑參數
- `force`：必須為 `true`（修訂版本不支援回收桶機制）
  - 未帶 `force=true` → 400 `rest_trash_not_supported`

#### 商業邏輯
1. 解析父範本並取得 `wp_id`
2. 驗證修訂版本存在且屬於該父範本
3. 呼叫 `wp_delete_post_revision($revision_id)` 永久刪除
4. 回傳被刪除修訂版本的完整資訊

#### 副作用
- 從 `wp_posts` 資料表永久刪除修訂版本記錄
- 觸發 `wp_delete_post_revision` action hook

## 3. 回應格式

### Context: view/edit
```json
{
  "id": 456,
  "parent": 123,
  "author": 1,
  "date": "2026-01-15T10:00:00",
  "date_gmt": "2026-01-15T02:00:00",
  "modified": "2026-01-15T10:00:00",
  "modified_gmt": "2026-01-15T02:00:00",
  "slug": "123-revision-v1",
  "guid": {"rendered": "https://example.com/?p=456"},
  "title": {"rendered": "Index", "raw": "Index"},
  "content": {
    "rendered": "<header>...</header>...",
    "raw": "<!-- wp:template-part {\"slug\":\"header\"} /-->..."
  }
}
```

### Context: embed
僅包含：`id`、`parent`、`author`、`date`

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 刪除必須 force=true | Feature 正確描述 force=true 為必要 | 核心中修訂版本不支援 trash，`force` 未帶或為 false 回傳 400 |
| 預設排序 | Feature 描述預設依日期降序 | 與核心一致，`orderby=date`、`order=desc` |
| 父範本驗證 | Feature 描述父範本不存在回傳 404 | 核心確實驗證父範本存在性 |
| per_page 上限 | Feature 描述 per_page 最大 100 | 核心 schema 中 `per_page` 的 `maximum` 為 100 |
| 修訂版本欄位 | Feature 列出基本欄位 | 核心可能包含額外欄位如 `guid`、`excerpt` 等 |
| 主題範本修訂版本 | Feature 未區分主題/自訂範本 | 純主題範本（無 wp_id）不會有修訂版本，查詢回傳空陣列 |
