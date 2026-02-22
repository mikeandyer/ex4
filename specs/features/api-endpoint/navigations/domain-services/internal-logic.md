> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 導航 (Navigations) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-posts-controller.php`（服務 `wp_navigation` post type）
>
> 此控制器管理 `wp_navigation` post type 的 CRUD 操作，使用標準的 Posts Controller。

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [建立 (CREATE)](#21-建立-create)
   - 2.2 [讀取 (GET)](#22-讀取-get)
   - 2.3 [更新 (UPDATE)](#23-更新-update)
   - 2.4 [刪除 (DELETE)](#24-刪除-delete)
   - 2.5 [列表 (LIST)](#25-列表-list)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

### 各角色 x 操作能力對照表

| 操作                       | Anonymous | Subscriber | Contributor | Author | Editor | Admin |
|---------------------------|:---------:|:----------:|:-----------:|:------:|:------:|:-----:|
| 讀取已發布導航              | OK        | OK         | OK          | OK     | OK     | OK    |
| 讀取 draft/private 導航    | --        | --         | --          | --     | OK     | OK    |
| edit context               | --        | --         | --          | --     | OK     | OK    |
| 建立導航                   | --        | --         | --          | --     | OK     | OK    |
| 更新導航                   | --        | --         | --          | --     | OK     | OK    |
| 刪除導航                   | --        | --         | --          | --     | OK     | OK    |

### WordPress Capability 對照

| Capability             | 觸發時機                                     |
|------------------------|---------------------------------------------|
| `edit_theme_options`   | 建立、更新、刪除導航（Editor+ 擁有）              |
| `read`                 | 讀取已發布的導航（公開可讀）                       |
| `edit_post`            | 讀取非 publish 狀態的導航                        |

---

## 2. 各操作內部邏輯

### 2.1 建立 (CREATE)

**端點**：`POST /wp/v2/navigation`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Editor+），否則回傳 403。

#### 輸入驗證

| 欄位    | 規則                                                                        |
|--------|-----------------------------------------------------------------------------|
| title  | 必填（規格要求）                                                              |
| content| 選填，區塊標記語言（block markup），如 `<!-- wp:navigation-link {...} /-->`      |
| status | 選填，預設 `draft`；可設為 `publish`、`private`、`draft`                        |
| slug   | 選填；若未提供則由 title 自動生成；碰撞時加數字後綴去重                            |

#### 商業邏輯

1. `post_type` 強制設為 `wp_navigation`。
2. status **預設為 `draft`**（不同於一般文章）。
3. slug 自動生成：由 title 衍生，碰撞時透過 `wp_unique_post_slug` 加後綴去重。
4. content 為區塊標記語言，用於定義導航的連結結構。

#### 副作用

- 回傳 HTTP **201 Created**，含 `Location` header。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/navigation/{id}`

#### 權限檢查

| 導航狀態   | 未認證 | Subscriber | Author | Editor+ |
|----------|--------|-----------|--------|---------|
| publish  | OK     | OK        | OK     | OK      |
| draft    | --     | --        | --     | OK      |
| private  | --     | --        | --     | OK      |
| trash    | --     | --        | --     | OK      |

- edit context 需要 `edit_post` capability（Editor+）。
- 導航不存在回傳 404（`navigation not found`）。

#### Context 控制

| 欄位          | view | edit | embed |
|--------------|:----:|:----:|:-----:|
| id           | OK   | OK   | OK    |
| title        | OK   | OK   | OK    |
| slug         | OK   | OK   | OK    |
| date         | OK   | OK   | OK    |
| date_gmt     | OK   | OK   | --    |
| modified     | OK   | OK   | --    |
| modified_gmt | OK   | OK   | --    |
| status       | OK   | OK   | --    |
| type         | OK   | OK   | OK    |
| content      | OK   | OK   | --    |
| guid         | OK   | OK   | --    |

- title：view/embed 回傳 `{rendered}`；edit 額外含 `raw`。
- content：view 回傳 `{rendered}`；edit 額外含 `raw`。

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/navigation/{id}` 或 `PUT /wp/v2/navigation/{id}` 或 `PATCH /wp/v2/navigation/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Editor+），否則回傳 403。
3. 導航不存在回傳 404（`navigation not found`）。

#### 輸入驗證

- 與 CREATE 相同的欄位驗證規則。
- 所有欄位皆為選填（部分更新）。

#### 商業邏輯

- **部分更新 (Partial Update)**：僅更新請求中提供的欄位，未提供的欄位保持不變。
- 可更新的欄位包括：title、content、status、slug。
- `modified` 時間戳自動更新。
- 狀態轉換：
  - draft -> publish：發布導航。
  - publish -> private：設為私有。
  - 支援標準 post status 轉換。

#### 副作用

- 更新時自動建立修訂版本 (revision)。

---

### 2.4 刪除 (DELETE)

**端點**：`DELETE /wp/v2/navigation/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Editor+），否則回傳 403。
3. 導航不存在回傳 404（`navigation not found`）。

#### 商業邏輯

##### force=false（預設行為：移至回收桶）

- **支援回收桶**（不同於 nav_menu 和 nav_menu_item）。
- 呼叫 `wp_trash_post`，將 status 改為 `trash`。
- 回傳導航物件，status 為 `trash`。

##### force=true（永久刪除）

- 呼叫 `wp_delete_post`，永久移除。
- 回傳格式：`{ "deleted": true, "previous": { ... } }`

##### 還原（從回收桶恢復）

- 可透過更新操作將 status 從 `trash` 改回其他狀態。
- 還原後預設回到 `draft` 狀態。
- 非 trash 導航無法進行還原操作（回傳錯誤 `navigation is not in trash`）。

---

### 2.5 列表 (LIST)

**端點**：`GET /wp/v2/navigation`

#### 預設行為

- 僅回傳 `publish` 狀態的導航（未認證時）。
- 依 `date` **降序** 排列。
- 預設每頁 10 筆。

#### 查詢參數

| 參數       | 型別            | 預設值   | 說明                                                    |
|-----------|----------------|---------|--------------------------------------------------------|
| page      | integer        | 1       | 頁碼（1-based）                                          |
| per_page  | integer        | 10      | 每頁筆數，最大 100                                        |
| offset    | integer        | --      | 跳過前 N 筆                                               |
| order     | string         | `desc`  | `asc` / `desc`                                          |
| orderby   | string         | `date`  | `date` / `id` / `title` / `slug` / `include` / `modified` |
| search    | string         | --      | 搜尋關鍵字（標題 + 內容）                                   |
| status    | string / array | `publish`| 需認證才能篩選非 publish 狀態                               |
| context   | string         | `view`  | `view` / `edit` / `embed`                                |
| include   | array[integer] | --      | 僅包含指定 ID                                              |
| exclude   | array[integer] | --      | 排除指定 ID                                               |
| slug      | array[string]  | --      | 篩選指定 slug                                             |

#### 狀態篩選權限

- 未認證只能查 `publish`。
- Editor+ 可篩選 `draft`、`private`、`trash` 等狀態。
- 未認證使用者無法使用 `edit` context。

#### 回應 Headers

| Header           | 說明                |
|-----------------|---------------------|
| X-WP-Total      | 符合條件的總筆數      |
| X-WP-TotalPages | 總頁數               |

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位          | 型別          | view | edit | embed | 說明                                                |
|--------------|--------------|:----:|:----:|:-----:|-----------------------------------------------------|
| id           | integer      | OK   | OK   | OK    | 導航 ID                                              |
| date         | string (ISO) | OK   | OK   | OK    | 本地時間                                              |
| date_gmt     | string (ISO) | OK   | OK   | --    | GMT 時間                                              |
| guid         | object       | OK   | OK   | --    | 全域唯一識別碼                                         |
| modified     | string (ISO) | OK   | OK   | --    | 最後修改本地時間                                        |
| modified_gmt | string (ISO) | OK   | OK   | --    | 最後修改 GMT 時間                                      |
| slug         | string       | OK   | OK   | OK    | URL-friendly 名稱                                     |
| status       | string       | OK   | OK   | --    | draft / publish / private / trash                     |
| type         | string       | OK   | OK   | OK    | 固定為 `wp_navigation`                                 |
| title        | object       | OK   | OK   | OK    | view/embed: `{rendered}`; edit: `{rendered, raw}`      |
| content      | object       | OK   | OK   | --    | view: `{rendered}`; edit: `{rendered, raw}`             |

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案 **尚未覆蓋** 的項目：

| 編號 | 差異項目                           | WordPress Core 行為                                               | 目前規格狀態 |
|------|-------------------------------------|------------------------------------------------------------------|------------|
| G-01 | 已在 trash 的導航再次 trash         | `rest_already_trashed` 錯誤                                       | 未測試      |
| G-02 | 還原導航的原始狀態                   | WP Core 透過 `_wp_trash_meta_status` 儲存原始狀態還原                | 規格設計為還原至 draft |
| G-03 | 回應 Headers                        | `X-WP-Total`, `X-WP-TotalPages`, `Link` (prev/next)              | LIST 有驗證 total/total_pages 值，但未驗證 HTTP headers |
| G-04 | Revision 自動建立                    | 更新時自動建立修訂版本及 `_links` 中的 revision 連結                  | 未測試      |
| G-05 | date_gmt / modified_gmt             | 回應中含 GMT 版本時間欄位                                            | GET 有驗證欄位存在，但未驗證值的正確性 |
| G-06 | guid 欄位                           | 回應中含全域唯一識別碼                                               | GET 有驗證欄位存在 |
| G-07 | content block_version                | edit context 的 content 中可能含 `block_version` 欄位               | 未測試      |
| G-08 | Author 權限邊界                      | Author 角色的具體行為（無法建立但可讀取 publish）                     | 已測試 Author 無法建立/更新/刪除 |
| G-09 | 密碼保護                             | wp_navigation 是否支援密碼保護                                      | 未測試      |
| G-10 | include/exclude 列表篩選             | LIST 的 `include` / `exclude` 查詢參數                             | 未測試      |
| G-11 | modified_after/before 篩選           | LIST 的 `modified_after` / `modified_before` 查詢參數               | 未測試      |
| G-12 | link 欄位                            | 回應中含前台 URL                                                    | 未測試      |
