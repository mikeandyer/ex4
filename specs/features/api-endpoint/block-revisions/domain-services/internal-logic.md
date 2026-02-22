> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 區塊修訂版本 (Block Revisions) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-revisions-controller.php`
> 自動儲存：`wp-includes/rest-api/endpoints/class-wp-rest-autosaves-controller.php`（繼承自 Revisions Controller）
> 備註：區塊修訂版本與文章/頁面修訂版本共用同一個 `WP_REST_Revisions_Controller`，差異在於父物件類型為 `wp_block`，且**不包含 excerpt 欄位**

## 1. 權限模型

所有修訂版本操作均需認證，核心能力檢查基於**父區塊**的 `edit_post` 權限。

| 能力 (Capability) | 說明 | 最低角色 |
|-------------------|------|----------|
| `edit_post`（父區塊） | 列出/取得/建立自動儲存修訂版本 | Author（僅限自己的區塊） |
| `delete_post`（父區塊+修訂版本） | 刪除修訂版本 | Author（僅限自己的區塊） |

**角色權限矩陣：**

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| LIST | 403 | 403 | 自己的區塊 | OK | OK |
| GET | 403 | 403 | 自己的區塊 | OK | OK |
| CREATE autosave | 403 | 403 | 自己的區塊 | OK | OK |
| DELETE | 403 | 403 | 自己的區塊 | OK | OK |

## 2. 各操作內部邏輯

### 2.1 LIST（修訂版本列表）

**端點**：`GET /wp/v2/blocks/{parent}/revisions`

#### 權限檢查

1. 檢查用戶是否已認證 → 未認證回傳 `401`
2. 檢查父區塊是否存在 → 不存在回傳 `404`
3. 檢查 `edit_post` 能力（對父區塊）：
   - Author 對自己的區塊 → OK
   - Editor+ 對任何區塊 → OK
   - Author 對他人的區塊 → `403`
   - Contributor/Subscriber → `403`

#### 輸入驗證

| 參數 | 預設值 | 驗證規則 |
|------|--------|----------|
| page | 1 | >= 1 |
| per_page | 10 | 1-100，超過 100 回傳 `400` |
| offset | 0 | >= 0 |
| orderby | `date` | 限 `date`/`id`/`slug`/`include`/`relevance`/`include_slugs`/`title` |
| order | `desc` | 限 `asc`/`desc` |
| include | - | 修訂版本 ID 陣列 |
| exclude | - | 修訂版本 ID 陣列 |
| search | - | 搜尋標題/內容 |

#### 商業邏輯

1. 組建 `WP_Query`，條件為 `post_type = revision`、`post_parent = {parent}`
2. 預設依日期 + ID 降序排列
3. 回傳序列化後的修訂版本陣列

#### 副作用

- 無（純讀取操作）
- 回應標頭包含 `X-WP-Total`（總筆數）與 `X-WP-TotalPages`（總頁數）

### 2.2 GET（取得單一修訂版本）

**端點**：`GET /wp/v2/blocks/{parent}/revisions/{id}`

#### 權限檢查

1. 檢查用戶是否已認證 → 未認證回傳 `401`
2. 檢查父區塊是否存在 → 不存在回傳 `404`
3. 檢查 `edit_post` 能力（對父區塊） → 同 LIST
4. 檢查修訂版本是否存在 → 不存在回傳 `404`
5. **關鍵驗證**：修訂版本的 `post_parent` 必須等於請求中的 `{parent}` → 不匹配回傳 `404`

#### 輸入驗證

1. `context` 參數：限 `view`/`edit`/`embed`

#### 商業邏輯

依 context 回傳不同欄位集合。**注意：區塊不包含 excerpt 欄位**：

| 欄位 | view | edit | embed |
|------|------|------|-------|
| id | O | O | O |
| author | O | O | O |
| date | O | O | O |
| date_gmt | O | O | - |
| modified, modified_gmt | O | O | - |
| parent | O | O | O |
| slug | O | O | O |
| guid | O | O | - |
| title (rendered) | O | O | O |
| title (raw) | - | O | - |
| content (rendered) | O | O | - |
| content (raw) | - | O | - |
| ~~excerpt~~ | **不適用** | **不適用** | **不適用** |

> 區塊（`wp_block`）類型不支援 excerpt（摘要）欄位。區塊的 `content` 存放區塊標記（block markup），`title` 用於內部識別，通常不在前端顯示。

#### 副作用

- 無（純讀取操作）

### 2.3 DELETE（刪除修訂版本）

**端點**：`DELETE /wp/v2/blocks/{parent}/revisions/{id}?force=true`

#### 權限檢查

1. 檢查用戶是否已認證 → 未認證回傳 `401`
2. 檢查父區塊是否存在 → 不存在回傳 `404`
3. 檢查 `delete_post` 能力（對**父區塊**和**修訂版本本身**）：
   - Author 對自己區塊的修訂版本 → OK
   - Editor+ → OK
   - 其他角色 → `403`
4. 檢查修訂版本存在且 `post_parent` 匹配 → 不匹配回傳 `404`

#### 輸入驗證

1. **force=true 為必要**：修訂版本不支援回收桶機制
   - 不帶 `force` 或 `force=false` → 回傳 `501 Not Implemented`，訊息 `"revisions do not support trashing"`
2. 修訂版本 ID 必須存在

#### 商業邏輯

1. 透過 `wp_delete_post_revision()` 執行永久刪除
2. 從 `wp_posts` 表移除該修訂版本記錄
3. 父區塊不受任何影響（內容、狀態均不變）
4. 回傳格式：`{ "deleted": true, "previous": { ... } }`

#### 副作用

- `wp_posts` 表刪除該修訂版本記錄
- 關聯的 `wp_postmeta` 一併刪除
- 觸發 `wp_delete_post_revision` action hook
- 父區塊完全不受影響

### 2.4 CREATE Autosave（建立自動儲存）

**端點**：`POST /wp/v2/blocks/{parent}/autosaves`

#### 權限檢查

1. 檢查用戶是否已認證 → 未認證回傳 `401`
2. 檢查父區塊是否存在 → 不存在回傳 `404`
3. 檢查 `edit_post` 能力（對父區塊）：
   - Author 對自己的區塊 → OK
   - Editor+ → OK
   - 其他角色 → `403`

#### 輸入驗證

可選欄位：`title`、`content`、`author`

> **注意**：區塊的自動儲存**不包含 excerpt 參數**，因為 `wp_block` 類型不支援摘要。

#### 商業邏輯

WordPress 採用**雙路徑策略**（與文章/頁面修訂版本相同的邏輯）：

**路徑 A — 草稿直接更新：**
滿足以下全部條件時觸發：
1. 父區塊 status 為 `draft` 或 `auto-draft`
2. 當前用戶是區塊作者
3. 無 post lock（其他人未正在編輯）
4. 無即時協作衝突

→ 直接透過 `wp_update_post()` 更新父區塊本身（不建立修訂版本記錄）

**路徑 B — 建立自動儲存修訂版本：**
其他所有情況（包括已發布區塊）觸發 `create_post_autosave()`：

1. 透過 `normalize_whitespace()` 比較各欄位
2. **若內容與當前版本 + 現有自動儲存完全相同**：
   - 回傳既有自動儲存（no-op，不建立新記錄）
3. **若內容不同且該用戶已有自動儲存**：
   - **覆蓋**（OVERWRITE）既有的自動儲存記錄
4. **若內容不同且無既有自動儲存**：
   - 透過 `_wp_put_post_revision()` **建立新的**自動儲存修訂版本

關鍵行為：
- 定義 `DOING_AUTOSAVE` 常數（供 hook 判斷）
- **已發布區塊不會被修改** — 自動儲存完全隔離為修訂版本
- 每位用戶對每個區塊僅保留一份自動儲存

#### 副作用

- 路徑 A：`wp_posts` 表直接更新父區塊
- 路徑 B：`wp_posts` 表新增或覆蓋一筆 `post_type = revision` 記錄
- `DOING_AUTOSAVE` 常數被設定（影響其他 hook 的行為）

## 3. 回應格式

### 成功回應

| 操作 | HTTP 狀態碼 | 回應內容 |
|------|------------|----------|
| LIST | `200 OK` | 修訂版本物件陣列 + `X-WP-Total` / `X-WP-TotalPages` 標頭 |
| GET | `200 OK` | 單一修訂版本物件 |
| DELETE | `200 OK` | `{ "deleted": true, "previous": { ... } }` |
| CREATE autosave | `200 OK` | 自動儲存修訂版本物件 |

### 錯誤回應

| 情境 | HTTP 狀態碼 | 錯誤碼 |
|------|------------|--------|
| 未認證 | `401` | `rest_not_logged_in` |
| 無權限 | `403` | `rest_cannot_read` / `rest_cannot_delete` |
| 父區塊不存在 | `404` | `rest_post_invalid_parent` |
| 修訂版本不存在 | `404` | `rest_post_invalid_id` |
| parent 不匹配 | `404` | `rest_post_invalid_id` |
| 不帶 force=true 刪除 | `501` | `rest_trash_not_supported` |
| per_page 超限 | `400` | `rest_invalid_param` |

## 4. 與 Feature 規格的差異

| 項目 | WordPress Core 實際行為 | Feature 規格簡化 |
|------|------------------------|-----------------|
| 無 excerpt 欄位 | `wp_block` 類型不註冊 excerpt support | Feature 的自動儲存參數中正確排除 excerpt |
| 自動儲存雙路徑策略 | 草稿直接更新 vs. 建立修訂版本 | Feature 未區分路徑 A/B |
| normalize_whitespace 比較 | 自動儲存前比較內容是否真正變更 | Feature 未測試相同內容的 no-op 情境 |
| DOING_AUTOSAVE 常數 | 自動儲存時設定，影響其他 hook | Feature 未涵蓋 |
| post lock 機制 | 影響自動儲存走路徑 A 或 B | Feature 未涵蓋 |
| 刪除回傳格式 | `{ "deleted": true, "previous": { ... } }` | Feature 僅驗證 id 和 parent 欄位 |
| 501 狀態碼 | 不帶 force 時回傳 501（非 400） | Feature 以 "revisions do not support trashing" 訊息驗證 |
| 修訂版本 parent 不匹配 | 回傳 404（非 400） | Feature 正確反映此行為 |
| block markup 內容 | content 存放區塊標記語法 | Feature 未特別驗證 content 格式 |
| 與文章/頁面修訂版本的差異 | 共用 Controller，差異僅在 post type 和 excerpt 支援 | Feature 將端點路徑設為 `blocks` 並排除 excerpt |
