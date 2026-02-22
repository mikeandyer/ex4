> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 可重複使用區塊 (Blocks) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-blocks-controller.php`
> 繼承：`WP_REST_Posts_Controller`（針對 `wp_block` 文章類型）

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_posts`（on wp_block） | Editor+ | 建立、更新、列表、查看區塊 |
| `delete_posts`（on wp_block） | Editor+ | 刪除區塊（移至回收桶或永久刪除） |
| `publish_posts`（on wp_block） | Editor+ | 發布區塊（將狀態設為 publish） |
| `read`（on wp_block） | Editor+ | 讀取區塊內容 |

> **關鍵**：`wp_block` 文章類型的 `capability_type` 映射使得只有 Editor 以上角色才具備上述能力。Subscriber、Contributor、Author 均無法操作 `wp_block`。

## 2. 各操作內部邏輯

### 2.1 CreateBlock（建立區塊）

#### 權限檢查
- 呼叫 `current_user_can('edit_posts')`（針對 wp_block 文章類型）
- 未認證 → 401 `rest_cannot_create`
- 無權限 → 403 `rest_cannot_create`

#### 輸入驗證
- `title`：必填。透過 `WP_REST_Posts_Controller::create_item()` 的 schema 驗證，空標題回傳 400
- `status`：可選，預設 `draft`。僅接受 `publish`、`draft`、`pending`、`private`、`future`
- `slug`：可選，若提供則使用；若未提供則從 title 自動生成
- `content`：可選，儲存 block markup 原始碼
- `date`：可選，若 status=future 則必須為未來日期
- `password`：可選，設定密碼保護
- `meta`：可選，需符合已註冊的 meta key schema

#### 商業邏輯
1. 呼叫 `wp_insert_post()` 建立文章，`post_type` 固定為 `wp_block`
2. Slug 生成邏輯（`wp_unique_post_slug()`）：
   - 從 title sanitize 後產生 slug
   - 若 slug 重複，自動附加數字後綴（`-2`、`-3`...）
   - 自訂 slug 同樣經過去重處理
3. `type` 欄位唯讀，固定回傳 `wp_block`
4. `author` 自動設為當前用戶 ID

#### 副作用
- 寫入 `wp_posts` 資料表
- 若有 meta，寫入 `wp_postmeta` 資料表
- 觸發 `wp_insert_post` action hook
- 觸發 `rest_after_insert_wp_block` action hook

### 2.2 UpdateBlock（更新區塊）

#### 權限檢查
- 呼叫 `current_user_can('edit_post', $post_id)`
- 未認證 → 401；無權限 → 403

#### 輸入驗證
- 所有欄位皆為可選
- 驗證規則同 CreateBlock

#### 商業邏輯
1. 呼叫 `wp_update_post()` 更新文章
2. `modified` / `modified_gmt` 自動更新
3. 若變更 slug，同樣進行去重處理
4. `type` 不可變更

#### 副作用
- 更新 `wp_posts` 資料表
- 觸發 `wp_update_post` action hook
- 觸發 `rest_after_insert_wp_block` action hook

### 2.3 TrashBlock（移至回收桶）

#### 權限檢查
- 呼叫 `current_user_can('delete_post', $post_id)`
- 未認證 → 401；無權限 → 403

#### 輸入驗證
- 無額外參數（`force` 參數未帶或為 false）

#### 商業邏輯
1. 呼叫 `wp_trash_post($post_id)`
2. 原始狀態儲存於 `_wp_trash_meta_status` meta
3. 區塊狀態變更為 `trash`

#### 副作用
- 更新 `wp_posts.post_status` 為 `trash`
- 寫入 `_wp_trash_meta_status` 和 `_wp_trash_meta_time` meta
- 觸發 `wp_trash_post` action hook

### 2.4 DeleteBlock（永久刪除）

#### 權限檢查
- 同 TrashBlock

#### 輸入驗證
- `force=true` 必須明確傳入

#### 商業邏輯
1. 呼叫 `wp_delete_post($post_id, true)`
2. 從資料庫中永久移除文章記錄

#### 副作用
- 從 `wp_posts` 資料表刪除記錄
- 從 `wp_postmeta` 資料表刪除所有關聯 meta
- 觸發 `before_delete_post` 和 `deleted_post` action hook

### 2.5 GetBlock（取得單一區塊）

#### 權限檢查
- 呼叫 `current_user_can('edit_post', $post_id)` 或依據 post_status 判斷
- 所有狀態的 wp_block 均需 Editor+ 權限才能存取

#### 輸入驗證
- `id`：必填（路徑參數），必須為有效 post ID
- `context`：可選，`view`（預設）、`edit`、`embed`
- `password`：可選，密碼保護區塊需提供

#### 商業邏輯
1. 透過 `get_post()` 取得文章
2. 不存在 → 404
3. 依 context 決定回傳欄位範圍：
   - `view`：title.rendered、content.rendered（經過 `do_blocks()` 渲染）
   - `edit`：含 raw 原始值、password 等完整欄位
   - `embed`：僅 id、date、slug、type、link、title.rendered

#### 副作用
- 無（唯讀操作）

### 2.6 ListBlocks（區塊列表）

#### 權限檢查
- 呼叫 `current_user_can('edit_posts')`（on wp_block）

#### 輸入驗證
- `page`：預設 1，最小 1
- `per_page`：預設 10，最大 100
- `status`：預設 `publish`，可指定多個（如 `publish,draft`）
- `search`：搜尋關鍵字
- `orderby`：`author`、`date`、`id`、`modified`、`slug`、`title`、`relevance`
- `order`：`asc` 或 `desc`

#### 商業邏輯
1. 透過 `WP_Query` 查詢 `post_type=wp_block`
2. 套用篩選條件與排序
3. 回應標頭包含分頁資訊（`X-WP-Total`、`X-WP-TotalPages`）

#### 副作用
- 無（唯讀操作）

## 3. 回應格式

### Context: view（預設）
```json
{
  "id": 123,
  "date": "2026-01-15T10:00:00",
  "date_gmt": "2026-01-15T02:00:00",
  "guid": {"rendered": "https://example.com/?p=123"},
  "link": "https://example.com/wp_block/my-block/",
  "modified": "2026-01-15T10:00:00",
  "modified_gmt": "2026-01-15T02:00:00",
  "slug": "my-block",
  "status": "publish",
  "type": "wp_block",
  "title": {"rendered": "My Block"},
  "content": {"rendered": "<p>Block content</p>", "protected": false},
  "meta": {},
  "template": ""
}
```

### Context: edit
額外包含：`title.raw`、`content.raw`、`password`、`guid.raw`

### Context: embed
僅包含：`id`、`date`、`slug`、`type`、`link`、`title.rendered`

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| 刪除預設行為 | Feature 中 DELETE 不帶 force 預設移至回收桶 | WordPress 核心確實支援 trash 機制，`wp_block` 類型預設支援 trash |
| title 必填 | Feature 規格中 title 為必填 | WordPress Posts Controller 的 schema 中 title 標記為 required，與規格一致 |
| 密碼保護 | Feature 支援 password 欄位 | WordPress 核心支援所有文章類型的密碼保護 |
| Context 差異 | Feature 描述三種 context | 與 WordPress 核心一致，但核心的 embed context 可能包含更多 `_links` 資訊 |
| meta 欄位 | Feature 中可自由設定 meta | WordPress 核心僅允許設定已透過 `register_post_meta()` 註冊的 meta key |
