> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 渲染區塊 (Rendered Blocks) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-block-renderer-controller.php`

## 1. 權限模型

| 能力 (capability) | 對應角色 | 說明 |
|-------------------|---------|------|
| `edit_posts` | Contributor+ | 渲染動態區塊 |

> **關鍵**：此端點需要 `edit_posts` 能力。Contributor、Author、Editor、Administrator 均可使用。Subscriber 無此能力。此端點主要服務於區塊編輯器的伺服器端即時預覽功能。

## 2. 各操作內部邏輯

### 2.1 RenderBlock（渲染區塊）

#### 權限檢查
- 呼叫 `current_user_can('edit_posts')`
- 未認證 → 401 `rest_block_error_cannot_render`
- Subscriber → 403 `rest_block_error_cannot_render`
- 若提供 `post_id`，額外檢查 `current_user_can('edit_post', $post_id)`

#### 輸入驗證
- `name`：**必填**（路徑參數），格式為 `{namespace}/{block-name}`（如 `core/latest-posts`）
  - 格式驗證：必須包含 `/`，且 namespace 和 name 均不為空
  - 無效格式 → 400 `rest_block_error_invalid_name`
- `attributes`：可選，JSON 物件，區塊屬性
  - 依據區塊定義的 attributes schema 進行驗證
- `post_id`：可選，整數，提供渲染上下文的文章 ID
  - 若提供，該文章必須存在且用戶有編輯權限
  - 不存在 → 404
- `context`：可選，`view`（預設）或 `edit`

#### 商業邏輯
1. **區塊註冊驗證**：
   - 呼叫 `WP_Block_Type_Registry::get_instance()->get_registered($name)` 查詢
   - 區塊未註冊 → 404 `rest_block_error_invalid_name`
2. **動態區塊驗證**：
   - 檢查區塊類型物件是否具有 `render_callback`
   - 靜態區塊（無 render_callback）→ 400 `rest_block_error_invalid_name`（區塊不支援伺服器端渲染）
3. **Post 上下文設定**：
   - 若提供 `post_id`，呼叫 `get_post($post_id)` 取得文章
   - 設定全域 `$post` 變數，讓區塊渲染時可存取文章上下文
   - 呼叫 `setup_postdata($post)` 初始化文章資料
4. **區塊渲染**：
   - 組建區塊標記（block markup）：`<!-- wp:{name} {attributes_json} /-->`
   - 呼叫 `do_blocks($block_markup)` 執行伺服器端渲染
   - `do_blocks()` 內部會：
     - 解析區塊標記
     - 呼叫區塊的 `render_callback` 函式
     - 傳入 `attributes`（合併預設值與用戶提供值）
     - 傳入 `content`（區塊內嵌內容）
     - 傳入 `$block`（WP_Block 實例）
5. **回傳結果**：
   - `rendered` 欄位包含渲染後的 HTML 字串
6. **清理**：
   - 若有設定 Post 上下文，呼叫 `wp_reset_postdata()` 恢復全域狀態

#### 副作用
- 執行區塊的 `render_callback`，可能觸發資料庫查詢（如 `core/latest-posts` 會查詢最新文章）
- 暫時修改全域 `$post` 變數（事後恢復）
- **不寫入資料庫**
- 可能觸發其他區塊相關的 filter hooks（如 `render_block`、`render_block_{name}`）

## 3. 回應格式

```json
{
  "rendered": "<ul class=\"wp-block-latest-posts__list\">\n<li><a href=\"...\">First Post</a></li>\n<li><a href=\"...\">Second Post</a></li>\n</ul>"
}
```

> 回應僅包含 `rendered` 欄位。回傳的 HTML 內容取決於區塊的 `render_callback` 實作及當前系統狀態。

## 4. 與 Feature 規格的差異

| 項目 | Feature 規格 | WordPress 實際行為 |
|------|-------------|-------------------|
| HTTP 方法 | Feature 描述為 POST 端點 | 核心註冊為 `POST /wp/v2/block-renderer/{name}`，與 Feature 一致。也接受 `GET` 請求，但 POST 為主要使用方式 |
| 靜態區塊 | Feature 中渲染靜態區塊回傳 `block is not dynamic` | 核心回傳 `rest_block_error_invalid_name`，錯誤碼不同但效果一致 |
| post_id 驗證 | Feature 中不存在的 post_id 回傳 `post not found` | 核心可能回傳不同的錯誤碼，但 HTTP 狀態碼為 404 |
| attributes 預設值 | Feature 描述未提供 attributes 使用預設值 | 核心確實將用戶提供的 attributes 與區塊定義的 default 值合併 |
| 渲染結果 | Feature 中 rendered 為 HTML 字串 | 核心的渲染結果完全取決於區塊的 render_callback，可能包含任何 HTML |
| 區塊名稱格式 | Feature 中 `invalid-name` 回傳 `invalid block name` | 核心使用正則驗證格式 `(?P<name>[a-z0-9-]+/[a-z0-9-]+)`，不符合者回傳 404 路由未匹配 |
