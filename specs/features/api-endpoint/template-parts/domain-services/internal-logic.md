> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 模板組件 (Template Parts) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-templates-controller.php`
> 與範本（Templates）共用同一個 Controller，但針對 `wp_template_part` 文章類型

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_theme_options` | Administrator | 建立、更新、列表、查看模板組件 |
| `delete_templates`（custom post type cap） | Administrator | 刪除模板組件 |

> **關鍵**：與範本相同，模板組件操作需要 `edit_theme_options` 能力，僅 Administrator 擁有。

## 2. 各操作內部邏輯

### 2.1 CreateTemplatePart（建立模板組件）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`
- 未認證 → 401
- 非 Administrator → 403

#### 輸入驗證
- `slug`：**必填**，不可為空字串
- `area`：**必填**，指定模板組件的區域。接受值包含：
  - `header`：頁首區域
  - `footer`：頁尾區域
  - `sidebar`：側邊欄區域
  - `uncategorized`：未分類（預設回退值）
  - 其他自訂區域名稱
- `title`：可選，模板組件標題
- `content`：可選，block markup 內容
- `description`：可選，描述文字
- `status`：可選，預設 `publish`

#### 商業邏輯
1. **ID 生成**：格式為 `{theme}//{slug}`（同範本）
2. **唯一性檢查**：檢查是否已存在相同 `{theme}//{slug}` 的模板組件
3. **資料庫建立**：
   - 呼叫 `wp_insert_post()` 建立 `post_type=wp_template_part`
   - `area` 欄位儲存為 `wp_theme_area` taxonomy term
4. **欄位設定**：
   - `type` 固定為 `wp_template_part`
   - `source` 為 `custom`
   - `is_custom` 為 `true`
   - `has_theme_file` 為 `false`

#### 副作用
- 寫入 `wp_posts` 資料表（post_type = wp_template_part）
- 設定 `wp_theme_area` taxonomy 關聯
- 觸發 `rest_after_insert_wp_template_part` action hook

### 2.2 UpdateTemplatePart（更新模板組件）

#### 權限檢查
- 同 CreateTemplatePart

#### 輸入驗證
- 所有欄位皆為可選
- `area` 可更新（變更模板組件的區域歸屬）

#### 商業邏輯
1. **來源判斷**：與範本相同
   - 主題模板組件首次更新時，自動建立資料庫副本
   - 後續更新資料庫記錄
2. 若更新 `area`，同步更新 `wp_theme_area` taxonomy 關聯
3. `modified` / `modified_gmt` 自動更新

#### 副作用
- 更新或新建 `wp_posts` 資料表記錄
- 可能更新 taxonomy 關聯
- 觸發 `rest_after_insert_wp_template_part` action hook

### 2.3 DeleteTemplatePart（刪除模板組件）

#### 權限檢查
- 同範本的刪除權限

#### 輸入驗證
- `force`：可選，`true` 為永久刪除
- 模板組件必須存在，否則 → 404

#### 商業邏輯
1. 邏輯與範本刪除完全一致：
   - 自訂模板組件：可回收桶或永久刪除
   - 主題覆蓋模板組件：刪除後恢復主題原始版本
   - 純主題模板組件：無法刪除
2. 回傳被刪除模板組件的完整資訊

#### 副作用
- 從 `wp_posts` 資料表刪除或變更記錄
- 清除相關 taxonomy 關聯
- 觸發 `delete_post` / `wp_trash_post` action hook

### 2.4 GetTemplatePart（取得單一模板組件）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`

#### 輸入驗證
- `id`：路徑參數，格式為 `{theme}//{slug}`
- `context`：可選，`view`（預設）、`edit`、`embed`

#### 商業邏輯
1. 查詢邏輯同範本：資料庫優先，主題檔案為回退
2. 額外回傳 `area` 欄位

#### 副作用
- 無（唯讀操作）

### 2.5 ListTemplateParts（模板組件列表）

#### 權限檢查
- 呼叫 `current_user_can('edit_theme_options')`

#### 輸入驗證
- `area`：可選，依區域篩選（如 `header`、`footer`）
- `context`：可選，`view`（預設）、`edit`、`embed`

#### 商業邏輯
1. 合併資料庫與主題檔案系統中的模板組件
2. 若指定 `area`，僅回傳該區域的模板組件
3. 每個模板組件包含 `area` 欄位

#### 副作用
- 無（唯讀操作）

## 3. 回應格式

### Context: view/edit
```json
{
  "id": "twentytwentyfive//header",
  "theme": "twentytwentyfive",
  "slug": "header",
  "source": "theme",
  "origin": "theme",
  "type": "wp_template_part",
  "description": "The site header.",
  "title": {"rendered": "Header", "raw": "Header"},
  "status": "publish",
  "wp_id": 0,
  "has_theme_file": true,
  "is_custom": false,
  "author": 0,
  "area": "header",
  "modified": "2026-01-15T10:00:00",
  "content": {
    "raw": "<!-- wp:site-title /-->...",
    "rendered": "<h1>Site Title</h1>...",
    "block_version": 1
  }
}
```

> 與範本的回應格式相同，額外包含 `area` 欄位。

### Context: embed
僅包含：`id`、`slug`、`theme`、`type`、`title.rendered`、`area`

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| area 必填 | Feature 規格中 area 為必填 | 核心的 schema 中 area 非必填，若未提供則預設為 `uncategorized` |
| area 存儲 | Feature 未描述存儲方式 | 核心使用 `wp_theme_area` taxonomy 儲存 area 資訊 |
| 預設 area 值 | Feature 列出 header、footer、sidebar、uncategorized | 核心預設定義 `header`、`footer`、`uncategorized` 三個區域，`sidebar` 為主題自訂擴充 |
| 共用 Controller | Feature 未提及 | 模板組件與範本共用 `WP_REST_Templates_Controller`，差異在於 `post_type` 參數 |
| 預設狀態 | Feature 中預設為 publish | 與核心一致，`wp_template_part` 預設狀態為 `publish` |
