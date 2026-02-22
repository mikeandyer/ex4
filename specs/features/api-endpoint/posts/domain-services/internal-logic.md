> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# Posts — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-posts-controller.php`
>
> 此控制器同時服務 `post` 與 `page` 兩種 post type。本文件僅記錄 **post** 類型的行為。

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

| 操作 / 能力                  | Subscriber | Contributor | Author | Editor | Admin |
|------------------------------|:----------:|:-----------:|:------:|:------:|:-----:|
| 建立文章 (draft/pending)      | --         | OK          | OK     | OK     | OK    |
| 建立文章 (publish/private/future) | --    | --          | OK     | OK     | OK    |
| 設定 sticky                   | --         | --          | --     | OK     | OK    |
| 指定他人為 author              | --         | --          | --     | OK     | OK    |
| 指派分類法 term (assign_term)  | --         | --          | OK     | OK     | OK    |
| 讀取已發布文章                 | OK         | OK          | OK     | OK     | OK    |
| 讀取未發布文章 (自己的)         | --         | OK          | OK     | OK     | OK    |
| 讀取未發布文章 (他人的)         | --         | --          | --     | OK     | OK    |
| 讀取 private 文章              | --         | --          | --     | OK     | OK    |
| edit context                   | --         | OK (自己)   | OK (自己) | OK  | OK    |
| 更新自己的文章                 | --         | OK          | OK     | OK     | OK    |
| 更新他人的文章                 | --         | --          | --     | OK     | OK    |
| 將文章發布 (status -> publish) | --         | --          | OK     | OK     | OK    |
| 刪除自己的文章                 | --         | --          | OK     | OK     | OK    |
| 刪除他人的文章                 | --         | --          | --     | OK     | OK    |

### WordPress Capability 對照

| Capability             | 觸發時機                                                |
|------------------------|--------------------------------------------------------|
| `create_posts`         | 建立文章的基礎權限                                      |
| `publish_posts`        | 將 status 設為 publish / private / future，或設 sticky=true |
| `edit_others_posts`    | 指定 author 為他人、更新他人的文章                        |
| `edit_post`            | 更新特定文章（對照 post 擁有者）                          |
| `delete_post`          | 刪除特定文章（對照 post 擁有者）                          |
| `read_post`            | 讀取非 publish 狀態的文章                                |
| `read_private_posts`   | 列表中篩選 private 狀態                                  |
| `assign_term`          | 建立 / 更新時指派 category 或 tag                        |

---

## 2. 各操作內部邏輯

### 2.1 建立 (CREATE)

**端點**：`POST /wp/v2/posts`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `create_posts` capability（Contributor+），否則回傳 403。
3. 若 status 為 `publish` / `private` / `future`，或 `sticky=true`：需 `publish_posts`（Author+）。
4. 若指定的 `author` 不是當前用戶：需 `edit_others_posts`（Editor+）。
5. 若帶有 categories 或 tags：需對應 taxonomy 的 `assign_term` capability。

#### 輸入驗證

| 欄位        | 規則                                                                                      |
|------------|------------------------------------------------------------------------------------------|
| title      | 規格要求必填（WP Core 本身不強制）；不得超過 200 字元（規格規則）                               |
| format     | 必須為有效 enum：`standard`, `aside`, `chat`, `gallery`, `link`, `image`, `quote`, `status`, `video`, `audio` |
| categories | 陣列中每個 term ID 必須存在，否則回傳 `invalid term id`                                      |
| tags       | 同 categories                                                                             |
| date       | 當 status=`future` 時必填，否則回傳 `date is required for future status`                    |
| slug       | 選填，若未提供則自動由標題生成；碰撞時透過 `wp_unique_post_slug` 加 `-2` 後綴                  |
| password   | 與 sticky 互斥（WP Core 拒絕同時設定兩者）                                                   |

#### 商業邏輯

1. `post_type` 強制設為 `post`。
2. status 預設為 `draft`。
3. 呼叫 `wp_insert_post`（with `wp_slash`）建立文章。
4. 依序執行後續操作：
   - `set_post_format` — 設定文章格式
   - `handle_featured_media` — 設定特色圖片（`set_post_thumbnail`）
   - `stick_post` / `unstick_post` — 設定或移除置頂
   - `handle_terms` — 透過 `wp_set_object_terms` 關聯 categories / tags
   - meta update — 更新自訂中繼資料
5. comment_status 預設 `open`；ping_status 預設 `open`。
6. author 預設為當前用戶。
7. slug 自動生成。

#### 副作用

| 階段 | Hook / 事件                            | 說明                        |
|------|---------------------------------------|-----------------------------|
| 前   | `rest_pre_insert_{post_type}` filter  | 可攔截並修改即將寫入的資料    |
| 後   | `rest_insert_{post_type}` action      | 文章剛寫入完成後觸發          |
| 後   | `wp_after_insert_post`                | WordPress Core 內部 hook     |
| 後   | `rest_after_insert_{post_type}`       | 所有後續操作（terms, meta）完成 |

- 回傳 HTTP **201 Created**，含 `Location` header 指向新文章 URL。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/posts/{id}`

#### 權限檢查

| 文章狀態  | 未認證 | 一般用戶   | 作者本人     | Editor+      |
|----------|--------|-----------|-------------|-------------|
| publish  | OK     | OK        | OK          | OK          |
| draft    | --     | --        | OK          | OK          |
| pending  | --     | --        | OK          | OK          |
| private  | --     | --        | --          | OK          |
| trash    | --     | --        | OK          | OK          |
| future   | --     | --        | OK          | OK          |

- edit context 需要 `edit_post` capability。
- 文章不存在回傳 404（`post not found`）。

#### 密碼保護文章

- 需在請求中提供正確密碼才可讀取內容。
- 密碼錯誤：回傳錯誤（`incorrect password`）。
- 未提供密碼：回傳錯誤（`password required`）。
- 擁有 `edit_post` capability（作者本人或 Editor+）可繞過密碼限制。
- 在 WP Core 原始行為中，錯誤/未提供密碼時 content 與 excerpt 的 rendered 為空字串，並標記 `protected: true`。

#### Context 控制

| 欄位                 | view | edit | embed |
|---------------------|:----:|:----:|:-----:|
| id                  | OK   | OK   | OK    |
| date                | OK   | OK   | OK    |
| date_gmt            | OK   | OK   | --    |
| guid (rendered)     | OK   | OK   | --    |
| modified            | OK   | OK   | --    |
| modified_gmt        | OK   | OK   | --    |
| slug                | OK   | OK   | OK    |
| status              | OK   | OK   | --    |
| type                | OK   | OK   | OK    |
| link                | OK   | OK   | OK    |
| title (rendered)    | OK   | OK   | OK    |
| title (raw)         | --   | OK   | --    |
| content (rendered)  | OK   | OK   | --    |
| content (raw)       | --   | OK   | --    |
| content (protected) | OK   | OK   | --    |
| content (block_version) | -- | OK | --    |
| excerpt (rendered)  | OK   | OK   | OK    |
| excerpt (raw)       | --   | OK   | --    |
| excerpt (protected) | OK   | OK   | OK    |
| author              | OK   | OK   | OK    |
| featured_media      | OK   | OK   | OK    |
| comment_status      | OK   | OK   | --    |
| ping_status         | OK   | OK   | --    |
| sticky              | OK   | OK   | --    |
| format              | OK   | OK   | --    |
| meta                | OK   | OK   | --    |
| categories          | OK   | OK   | --    |
| tags                | OK   | OK   | --    |
| class_list          | OK   | OK   | --    |
| password            | --   | OK   | --    |
| generated_slug      | --   | OK   | --    |
| permalink_template  | --   | OK   | --    |

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/posts/{id}` 或 `PUT /wp/v2/posts/{id}` 或 `PATCH /wp/v2/posts/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須對該文章擁有 `edit_post` capability。
   - Author 可更新自己的文章；Editor+ 可更新任何人的文章。
   - 其他 Author 無法更新他人文章，回傳 403。
3. 若變更 status 為 `publish` / `private` / `future`：需 `publish_posts`（Author+）。
4. 若變更 `author` 為他人：需 `edit_others_posts`（Editor+）。
5. 若變更 `sticky`：需 `publish_posts`（Editor+ 才有實際效用）。

#### 輸入驗證

- 與 CREATE 相同的欄位驗證規則。
- format 必須為有效 enum，否則回傳 `invalid post format`。
- 文章不存在回傳 404（`post not found`）。

#### 商業邏輯

- **部分更新 (Partial Update)**：僅更新請求中提供的欄位，未提供的欄位保持不變。
- 內部呼叫 `wp_update_post`，此操作會自動建立 **revision**。
- 後續操作與 CREATE 相同：set_post_format, handle_featured_media, sticky, handle_terms, meta update。
- `modified` 時間戳自動更新。

#### 副作用

- 與 CREATE 相同的 hook 序列。
- `wp_update_post` 內部自動建立文章修訂版 (revision)。

---

### 2.4 刪除 (DELETE)

**端點**：`DELETE /wp/v2/posts/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須對該文章擁有 `delete_post` capability。
   - Author 可刪除自己的文章；Editor+ 可刪除任何人的文章。
3. 文章不存在回傳 404（`post not found`）。

#### 商業邏輯

##### force=false（預設行為：移至回收桶）

- 呼叫 `wp_trash_post`。
- WordPress 內部將 status 改為 `trash`，並在 `_wp_trash_meta_status` 中儲存原始狀態。
- **已在回收桶的文章再次 trash 回傳錯誤**（WP Core 行為：`rest_already_trashed`）。
- 回傳文章物件，status 為 `trash`。

##### force=true（永久刪除）

- 呼叫 `wp_delete_post`。
- 永久移除：文章本體、所有 post_meta、term 關聯（categories, tags）、附屬的 comments。
- 回傳格式：`{ "deleted": true, "previous": { ... } }`

##### 還原 (非標準 REST 操作)

- 規格中定義了從回收桶還原的操作。
- 還原後狀態回到 `draft`（WP Core 透過 `_wp_trash_meta_status` 儲存的原始狀態還原）。
- 非 trash 文章無法還原，回傳錯誤（`post is not in trash`）。

---

### 2.5 列表 (LIST)

**端點**：`GET /wp/v2/posts`

#### 預設行為

- 僅回傳 `publish` 狀態的文章。
- 依 `date` 降序排列。
- 每頁 10 筆。

#### 查詢參數

| 參數              | 型別               | 預設值      | 說明                                                              |
|------------------|--------------------|------------|------------------------------------------------------------------|
| page             | integer            | 1          | 頁碼（1-based）                                                   |
| per_page         | integer            | 10         | 每頁筆數，最大 100                                                 |
| offset           | integer            | --         | 跳過前 N 筆                                                       |
| order            | string             | `desc`     | `asc` / `desc`                                                    |
| orderby          | string             | `date`     | `author` / `date` / `id` / `include` / `modified` / `parent` / `relevance` / `slug` / `include_slugs` / `title` / `menu_order` |
| search           | string             | --         | 全文搜尋（標題 + 內容 + 摘要）                                      |
| search_columns   | array[string]      | --         | 限定搜尋欄位：`post_title` / `post_content` / `post_excerpt`       |
| status           | string / array     | `publish`  | 需認證才能篩選非 publish 狀態                                       |
| author           | integer / array    | --         | 篩選指定作者                                                       |
| author_exclude   | integer / array    | --         | 排除指定作者                                                       |
| include          | array[integer]     | --         | 僅包含指定 ID                                                      |
| exclude          | array[integer]     | --         | 排除指定 ID                                                       |
| slug             | array[string]      | --         | 篩選指定 slug                                                     |
| after            | ISO8601            | --         | 發布日期在此之後                                                    |
| before           | ISO8601            | --         | 發布日期在此之前                                                    |
| modified_after   | ISO8601            | --         | 修改日期在此之後                                                    |
| modified_before  | ISO8601            | --         | 修改日期在此之前                                                    |
| sticky           | boolean            | --         | `true` 僅置頂；`false` 排除置頂                                     |
| categories       | array[integer]     | --         | 篩選關聯指定分類的文章                                               |
| categories_exclude | array[integer]   | --         | 排除關聯指定分類的文章                                               |
| tags             | array[integer]     | --         | 篩選關聯指定標籤的文章                                               |
| tags_exclude     | array[integer]     | --         | 排除關聯指定標籤的文章                                               |
| tax_relation     | string             | --         | `AND`（同時符合所有 taxonomy 條件）/ `OR`（符合任一即可）              |
| format           | string / array     | --         | 篩選指定文章格式                                                    |
| context          | string             | `view`     | `view` / `edit` / `embed`                                         |

#### 查詢邏輯

1. **狀態篩選權限**：
   - 未認證只能查 `publish`。
   - Author 可篩選自己的 `draft` / `pending`。
   - Editor+ 可篩選所有人的任何狀態。
   - `private` 需 `read_private_posts` capability。
2. **置頂處理**：
   - `sticky=true`：查詢置頂 ID 列表，僅回傳這些 ID 對應的文章。
   - `sticky=false`：排除置頂 ID 列表。
3. **搜尋**：
   - 預設搜尋 `post_title`、`post_content`、`post_excerpt`。
   - 可透過 `search_columns` 限定搜尋欄位。
   - 使用 `relevance` 排序時需提供 `search` 參數。
4. **orderby=include**：按 `include` 陣列中的 ID 順序排列。

#### 回應 Headers

| Header           | 說明                           |
|-----------------|-------------------------------|
| X-WP-Total      | 符合條件的總筆數                |
| X-WP-TotalPages | 總頁數                         |
| Link            | prev / next 分頁連結（rel）     |

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位                | 型別           | view | edit | embed | 說明                                                 |
|---------------------|---------------|:----:|:----:|:-----:|-----------------------------------------------------|
| id                  | integer       | OK   | OK   | OK    | 文章 ID                                              |
| date                | string (ISO)  | OK   | OK   | OK    | 本地時間                                              |
| date_gmt            | string (ISO)  | OK   | OK   | --    | GMT 時間                                              |
| guid                | object        | OK   | OK   | --    | view: `{rendered}`; edit: `{rendered, raw}`           |
| modified            | string (ISO)  | OK   | OK   | --    | 最後修改本地時間                                       |
| modified_gmt        | string (ISO)  | OK   | OK   | --    | 最後修改 GMT 時間                                      |
| slug                | string        | OK   | OK   | OK    | URL-friendly 名稱                                     |
| status              | string        | OK   | OK   | --    | draft / publish / pending / private / trash / future   |
| type                | string        | OK   | OK   | OK    | 固定為 `post`                                          |
| link                | string (URL)  | OK   | OK   | OK    | 文章前台 URL                                           |
| password            | string        | --   | OK   | --    | 文章密碼（僅 edit context）                             |
| title               | object        | OK   | OK   | OK    | view/embed: `{rendered}`; edit: `{rendered, raw}`      |
| content             | object        | OK   | OK   | --    | `{rendered, protected}`; edit 額外含 `raw`, `block_version` |
| excerpt             | object        | OK   | OK   | OK    | `{rendered, protected}`; edit 額外含 `raw`              |
| author              | integer       | OK   | OK   | OK    | 作者 user ID                                           |
| featured_media      | integer       | OK   | OK   | OK    | 特色圖片 attachment ID（0 表示無）                       |
| comment_status      | string        | OK   | OK   | --    | `open` / `closed`                                      |
| ping_status         | string        | OK   | OK   | --    | `open` / `closed`                                      |
| sticky              | boolean       | OK   | OK   | --    | 是否置頂                                                |
| format              | string        | OK   | OK   | --    | 文章格式（standard / aside / gallery / ...）             |
| meta                | object        | OK   | OK   | --    | 自訂中繼資料                                            |
| categories          | array[int]    | OK   | OK   | --    | 關聯的分類 ID 陣列                                      |
| tags                | array[int]    | OK   | OK   | --    | 關聯的標籤 ID 陣列                                      |
| class_list          | array[string] | OK   | OK   | --    | CSS class 列表                                          |
| generated_slug      | string        | --   | OK   | --    | 系統自動產生的 slug（僅 edit context）                    |
| permalink_template  | string        | --   | OK   | --    | 固定連結模板（僅 edit context）                           |

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案 **尚未覆蓋** 的項目：

### 未涵蓋的邏輯

| 編號 | 差異項目                            | WordPress Core 行為                                                   | 目前規格狀態 |
|------|-------------------------------------|----------------------------------------------------------------------|------------|
| G-01 | password + sticky 互斥               | 同時設定 password 與 sticky=true 時回傳錯誤                            | 未測試      |
| G-02 | 已在回收桶的文章再 trash              | `rest_already_trashed` 錯誤                                          | 未測試      |
| G-03 | search_semantics=exact               | 精確搜尋模式                                                         | 未測試      |
| G-04 | format 列表篩選                       | LIST 操作的 `format` 查詢參數                                         | 未測試      |
| G-05 | include_slugs orderby                 | `orderby=include_slugs` 按 slug 陣列順序排列                          | 未測試      |
| G-06 | guid 欄位                            | view context 回傳 `guid.rendered`；edit context 回傳 `guid.raw`       | GET 有檢查 guid 不為空，但未驗證結構 |
| G-07 | date_gmt / modified_gmt              | 回應中含 GMT 版本時間欄位                                              | 未測試      |
| G-08 | class_list                            | 回應中含 CSS class 列表                                               | 未測試      |
| G-09 | block_version                         | edit context 的 content 中含 `block_version` 欄位                     | 未測試      |
| G-10 | Admin 角色顯式測試                    | Admin 角色的各項操作                                                   | 未測試（僅測到 Editor） |
| G-11 | assign_term capability                | 建立/更新時指派 term 需要 assign_term 權限                             | 未單獨測試（僅測試 term ID 有效性） |
| G-12 | featured_media CRUD                   | 設定、更新、移除特色圖片                                               | 未測試      |
| G-13 | 回應 Headers                          | `X-WP-Total`, `X-WP-TotalPages`, `Link` (prev/next)                  | LIST 有驗證 total/total_pages 值，但未驗證 HTTP headers |
| G-14 | Revision 連結                         | 更新後自動建立的 revision 及相關 _links                                 | 未測試      |
| G-15 | 密碼保護文章 — 空內容回傳             | WP Core 在密碼錯誤/未提供時回傳空 rendered + protected:true，而非錯誤   | 規格設計為回傳錯誤訊息（與 WP Core 行為不同） |
| G-16 | modified_before 列表篩選              | LIST 的 `modified_before` 查詢參數                                    | 未測試（僅測試 modified_after） |
| G-17 | 刪除回應格式                          | force=true 時回傳 `{deleted: true, previous: {...}}`                  | 未驗證回應結構 |
| G-18 | Contributor 刪除權限                  | Contributor 在 WP Core 中無法刪除文章（即使是自己的已發布文章）           | 未測試      |
