> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# Pages — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-posts-controller.php`
>
> 此控制器同時服務 `post` 與 `page` 兩種 post type。本文件僅記錄 **page** 類型的行為。
> Pages 為階層式 (hierarchical) post type，支援 parent、menu_order、template，但不支援 format、sticky、categories、tags。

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

| 操作 / 能力                       | Subscriber | Contributor | Author | Editor | Admin |
|-----------------------------------|:----------:|:-----------:|:------:|:------:|:-----:|
| 建立頁面 (draft/pending)           | --         | OK          | OK     | OK     | OK    |
| 建立頁面 (publish/private/future)  | --         | --          | OK     | OK     | OK    |
| 指定他人為 author                  | --         | --          | --     | OK     | OK    |
| 讀取已發布頁面                     | OK         | OK          | OK     | OK     | OK    |
| 讀取未發布頁面 (自己的)             | --         | OK          | OK     | OK     | OK    |
| 讀取未發布頁面 (他人的)             | --         | --          | --     | OK     | OK    |
| 讀取 private 頁面                  | --         | --          | --     | OK     | OK    |
| edit context                       | --         | OK (自己)   | OK (自己) | OK  | OK    |
| 更新自己的頁面                     | --         | OK          | OK     | OK     | OK    |
| 更新他人的頁面                     | --         | --          | --     | OK     | OK    |
| 將頁面發布 (status -> publish)     | --         | --          | OK     | OK     | OK    |
| 刪除自己的頁面                     | --         | --          | OK     | OK     | OK    |
| 刪除他人的頁面                     | --         | --          | --     | OK     | OK    |

### WordPress Capability 對照

| Capability             | 觸發時機                                                  |
|------------------------|---------------------------------------------------------|
| `create_posts`         | 建立頁面的基礎權限                                        |
| `publish_posts`        | 將 status 設為 publish / private / future                 |
| `edit_others_posts`    | 指定 author 為他人、更新他人的頁面                          |
| `edit_post`            | 更新特定頁面（對照 post 擁有者）                            |
| `delete_post`          | 刪除特定頁面（對照 post 擁有者）                            |
| `read_post`            | 讀取非 publish 狀態的頁面                                  |
| `read_private_posts`   | 列表中篩選 private 狀態                                    |

> 注意：Pages 不支援 categories / tags，因此不涉及 `assign_term` capability。

### 與 Posts 的結構差異

| 特性            | Posts          | Pages          |
|----------------|---------------|---------------|
| 階層式          | 否             | 是             |
| parent 欄位     | 否             | 是 (integer, 預設 0) |
| menu_order 欄位 | 否             | 是 (integer, 預設 0) |
| template 欄位   | 否             | 是 (string, 需驗證佈景主題模板) |
| format 欄位     | 是             | 否             |
| sticky          | 是             | 否             |
| categories/tags | 是             | 否             |

---

## 2. 各操作內部邏輯

### 2.1 建立 (CREATE)

**端點**：`POST /wp/v2/pages`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `create_posts` capability（Contributor+），否則回傳 403。
3. 若 status 為 `publish` / `private` / `future`：需 `publish_posts`（Author+）。
4. 若指定的 `author` 不是當前用戶：需 `edit_others_posts`（Editor+）。

#### 輸入驗證

| 欄位        | 規則                                                                                     |
|------------|-----------------------------------------------------------------------------------------|
| title      | 規格要求必填（WP Core 本身不強制）；不得超過 200 字元（規格規則）                              |
| date       | 當 status=`future` 時必填，否則回傳 `date is required for future status`                   |
| slug       | 選填，若未提供則自動由標題生成；碰撞時透過 `wp_unique_post_slug` 加 `-2` 後綴                 |
| parent     | 若提供，必須為有效的頁面 ID，否則回傳 `parent page not found`                                |
| template   | 若提供，必須為佈景主題中已註冊的模板名稱，否則回傳 `invalid page template`                     |
| password   | 與 sticky 互斥（但 pages 不支援 sticky，此規則在 pages 不適用）                              |

#### 商業邏輯

1. `post_type` 強制設為 `page`。
2. status 預設為 `draft`。
3. 呼叫 `wp_insert_post`（with `wp_slash`）建立頁面。
4. 依序執行後續操作：
   - `handle_featured_media` — 設定特色圖片（`set_post_thumbnail`）
   - `handle_template` — 設定頁面模板
   - meta update — 更新自訂中繼資料
5. 預設值：
   - comment_status: `open`
   - ping_status: `open`
   - menu_order: `0`
   - parent: `0`（頂層頁面）
   - author: 當前用戶
6. slug 自動生成。

#### 副作用

| 階段 | Hook / 事件                          | 說明                        |
|------|-------------------------------------|-----------------------------|
| 前   | `rest_pre_insert_{post_type}` filter | 可攔截並修改即將寫入的資料    |
| 後   | `rest_insert_{post_type}` action     | 頁面剛寫入完成後觸發          |
| 後   | `wp_after_insert_post`               | WordPress Core 內部 hook     |
| 後   | `rest_after_insert_{post_type}`      | 所有後續操作（template, meta）完成 |

- 回傳 HTTP **201 Created**，含 `Location` header 指向新頁面 URL。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/pages/{id}`

#### 權限檢查

| 頁面狀態  | 未認證 | 一般用戶   | 作者本人     | Editor+      |
|----------|--------|-----------|-------------|-------------|
| publish  | OK     | OK        | OK          | OK          |
| draft    | --     | --        | OK          | OK          |
| pending  | --     | --        | OK          | OK          |
| private  | --     | --        | --          | OK          |
| trash    | --     | --        | OK          | OK          |
| future   | --     | --        | OK          | OK          |

- edit context 需要 `edit_post` capability。
- 頁面不存在回傳 404（`page not found`）。

#### 密碼保護頁面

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
| parent              | OK   | OK   | --    |
| menu_order          | OK   | OK   | --    |
| template            | OK   | OK   | --    |
| meta                | OK   | OK   | --    |
| class_list          | OK   | OK   | --    |
| password            | --   | OK   | --    |
| generated_slug      | --   | OK   | --    |
| permalink_template  | --   | OK   | --    |

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/pages/{id}` 或 `PUT /wp/v2/pages/{id}` 或 `PATCH /wp/v2/pages/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須對該頁面擁有 `edit_post` capability。
   - Author 可更新自己的頁面；Editor+ 可更新任何人的頁面。
   - 其他 Author 無法更新他人頁面，回傳 403。
3. 若變更 status 為 `publish` / `private` / `future`：需 `publish_posts`（Author+）。
4. 若變更 `author` 為他人：需 `edit_others_posts`（Editor+）。

#### 輸入驗證

- 與 CREATE 相同的欄位驗證規則。
- parent 不可設為自身，否則回傳 `page cannot be its own parent`。
- parent 若指向不存在的頁面，回傳 `parent page not found`。
- template 必須為有效的佈景主題模板，否則回傳 `invalid page template`。
- 頁面不存在回傳 404（`page not found`）。

#### 商業邏輯

- **部分更新 (Partial Update)**：僅更新請求中提供的欄位，未提供的欄位保持不變。
- 內部呼叫 `wp_update_post`，此操作會自動建立 **revision**。
- 後續操作與 CREATE 相同：handle_featured_media, handle_template, meta update。
- `modified` 時間戳自動更新。
- 可變更 parent（從頂層移到子層、或從子層提升到頂層 parent=0）。
- 可變更 menu_order。

#### 副作用

- 與 CREATE 相同的 hook 序列。
- `wp_update_post` 內部自動建立頁面修訂版 (revision)。

---

### 2.4 刪除 (DELETE)

**端點**：`DELETE /wp/v2/pages/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須對該頁面擁有 `delete_post` capability。
   - Author 可刪除自己的頁面；Editor+ 可刪除任何人的頁面。
3. 頁面不存在回傳 404（`page not found`）。

#### 商業邏輯

##### force=false（預設行為：移至回收桶）

- 呼叫 `wp_trash_post`。
- WordPress 內部將 status 改為 `trash`，並在 `_wp_trash_meta_status` 中儲存原始狀態。
- **已在回收桶的頁面再次 trash 回傳錯誤**（WP Core 行為：`rest_already_trashed`）。
- 回傳頁面物件，status 為 `trash`。

##### force=true（永久刪除）

- 呼叫 `wp_delete_post`。
- 永久移除：頁面本體、所有 post_meta、附屬的 comments。
- **子頁面處理**：永久刪除父頁面時，其子頁面的 parent 會被設為 `0`（提升為頂層頁面）。
- 回傳格式：`{ "deleted": true, "previous": { ... } }`

##### 還原 (非標準 REST 操作)

- 規格中定義了從回收桶還原的操作。
- 還原後狀態回到 `draft`（WP Core 透過 `_wp_trash_meta_status` 儲存的原始狀態還原）。
- 還原後保留父頁面階層關係。
- 非 trash 頁面無法還原，回傳錯誤（`page is not in trash`）。

---

### 2.5 列表 (LIST)

**端點**：`GET /wp/v2/pages`

#### 預設行為

- 僅回傳 `publish` 狀態的頁面。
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
| parent           | array[integer]     | --         | 篩選指定父頁面的子頁面（`[0]` 表示頂層頁面）                          |
| parent_exclude   | array[integer]     | --         | 排除指定父頁面的子頁面                                               |
| context          | string             | `view`     | `view` / `edit` / `embed`                                         |

> 注意：Pages 不支援 `sticky`、`categories`、`categories_exclude`、`tags`、`tags_exclude`、`tax_relation`、`format` 等 Posts 專用參數。

#### 查詢邏輯

1. **狀態篩選權限**：
   - 未認證只能查 `publish`。
   - Author 可篩選自己的 `draft` / `pending`。
   - Editor+ 可篩選所有人的任何狀態。
   - `private` 需 `read_private_posts` capability。
2. **父頁面篩選**：
   - `parent=[PAGE-ID]`：僅回傳該頁面的直接子頁面。
   - `parent=[0]`：僅回傳頂層頁面（無父頁面）。
   - `parent_exclude=[PAGE-ID]`：排除該頁面的直接子頁面。
3. **搜尋**：
   - 預設搜尋 `post_title`、`post_content`、`post_excerpt`。
   - 可透過 `search_columns` 限定搜尋欄位。
   - 使用 `relevance` 排序時需提供 `search` 參數。
4. **menu_order 排序**：Pages 支援 `orderby=menu_order`，可依選單順序排列。
5. **orderby=include**：按 `include` 陣列中的 ID 順序排列。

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
| id                  | integer       | OK   | OK   | OK    | 頁面 ID                                              |
| date                | string (ISO)  | OK   | OK   | OK    | 本地時間                                              |
| date_gmt            | string (ISO)  | OK   | OK   | --    | GMT 時間                                              |
| guid                | object        | OK   | OK   | --    | view: `{rendered}`; edit: `{rendered, raw}`           |
| modified            | string (ISO)  | OK   | OK   | --    | 最後修改本地時間                                       |
| modified_gmt        | string (ISO)  | OK   | OK   | --    | 最後修改 GMT 時間                                      |
| slug                | string        | OK   | OK   | OK    | URL-friendly 名稱                                     |
| status              | string        | OK   | OK   | --    | draft / publish / pending / private / trash / future   |
| type                | string        | OK   | OK   | OK    | 固定為 `page`                                          |
| link                | string (URL)  | OK   | OK   | OK    | 頁面前台 URL                                           |
| password            | string        | --   | OK   | --    | 頁面密碼（僅 edit context）                             |
| title               | object        | OK   | OK   | OK    | view/embed: `{rendered}`; edit: `{rendered, raw}`      |
| content             | object        | OK   | OK   | --    | `{rendered, protected}`; edit 額外含 `raw`, `block_version` |
| excerpt             | object        | OK   | OK   | OK    | `{rendered, protected}`; edit 額外含 `raw`              |
| author              | integer       | OK   | OK   | OK    | 作者 user ID                                           |
| featured_media      | integer       | OK   | OK   | OK    | 特色圖片 attachment ID（0 表示無）                       |
| comment_status      | string        | OK   | OK   | --    | `open` / `closed`                                      |
| ping_status         | string        | OK   | OK   | --    | `open` / `closed`                                      |
| parent              | integer       | OK   | OK   | --    | 父頁面 ID（0 表示頂層頁面）                              |
| menu_order          | integer       | OK   | OK   | --    | 選單排序值（預設 0）                                     |
| template            | string        | OK   | OK   | --    | 頁面模板名稱（空字串表示預設模板）                        |
| meta                | object        | OK   | OK   | --    | 自訂中繼資料                                            |
| class_list          | array[string] | OK   | OK   | --    | CSS class 列表                                          |
| generated_slug      | string        | --   | OK   | --    | 系統自動產生的 slug（僅 edit context）                    |
| permalink_template  | string        | --   | OK   | --    | 固定連結模板（僅 edit context）                           |

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案 **尚未覆蓋** 的項目：

### 未涵蓋的邏輯

| 編號 | 差異項目                            | WordPress Core 行為                                                   | 目前規格狀態 |
|------|-------------------------------------|----------------------------------------------------------------------|------------|
| G-01 | 已在回收桶的頁面再 trash              | `rest_already_trashed` 錯誤                                          | 未測試      |
| G-02 | search_semantics=exact               | 精確搜尋模式                                                         | 未測試      |
| G-03 | include_slugs orderby                 | `orderby=include_slugs` 按 slug 陣列順序排列                          | 未測試      |
| G-04 | guid 欄位                            | view context 回傳 `guid.rendered`；edit context 回傳 `guid.raw`       | GET 有檢查 guid 不為空，但未驗證結構 |
| G-05 | date_gmt / modified_gmt              | 回應中含 GMT 版本時間欄位                                              | 未測試      |
| G-06 | class_list                            | 回應中含 CSS class 列表                                               | 未測試      |
| G-07 | block_version                         | edit context 的 content 中含 `block_version` 欄位                     | 未測試      |
| G-08 | Admin 角色顯式測試                    | Admin 角色的各項操作                                                   | 未測試（僅測到 Editor） |
| G-09 | featured_media CRUD                   | 設定、更新、移除特色圖片                                               | 未測試      |
| G-10 | 回應 Headers                          | `X-WP-Total`, `X-WP-TotalPages`, `Link` (prev/next)                  | LIST 有驗證 total/total_pages 值，但未驗證 HTTP headers |
| G-11 | Revision 連結                         | 更新後自動建立的 revision 及相關 _links                                 | 未測試      |
| G-12 | 密碼保護頁面 — 空內容回傳             | WP Core 在密碼錯誤/未提供時回傳空 rendered + protected:true，而非錯誤   | 規格設計為回傳錯誤訊息（與 WP Core 行為不同） |
| G-13 | modified_before 列表篩選              | LIST 的 `modified_before` 查詢參數                                    | 未測試（僅測試 modified_after） |
| G-14 | 刪除回應格式                          | force=true 時回傳 `{deleted: true, previous: {...}}`                  | 未驗證回應結構 |
| G-15 | Contributor 刪除權限                  | Contributor 在 WP Core 中無法刪除頁面（即使是自己的已發布頁面）           | 未測試      |
| G-16 | 循環 parent 檢測                      | WP Core 防止 A -> B -> A 循環 parent 設定                             | 僅測試自身為 parent，未測試多層循環 |
| G-17 | 子頁面永久刪除後的 parent 重設         | 永久刪除父頁面時子頁面 parent 設為 0                                    | 已測試      |
| G-18 | template 空字串重設                    | 傳入空字串可重設為預設模板                                              | 未測試      |
