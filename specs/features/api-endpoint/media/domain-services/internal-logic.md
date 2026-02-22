> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 媒體管理 (Media) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-attachments-controller.php`
> 繼承自 `class-wp-rest-posts-controller.php`

## 1. 權限模型

| 能力 (Capability) | 說明 | 最低角色 |
|-------------------|------|----------|
| `upload_files` | 上傳媒體檔案 | Author |
| `edit_post` | 編輯自己的媒體 | Author（僅限自己的） |
| `edit_others_posts` | 編輯他人的媒體 | Editor |
| `delete_post` | 刪除自己的媒體 | Author（僅限自己的） |
| `delete_others_posts` | 刪除他人的媒體 | Editor |
| `edit_published_posts` | 重新指定 author | Editor |

**角色權限矩陣：**

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|-----------|------------|--------|--------|--------------|
| CREATE（上傳） | 403 | 403 | OK | OK | OK |
| LIST（公開） | OK | OK | OK | OK | OK |
| LIST（trash/edit） | 403 | 403 | 僅自己 | OK | OK |
| GET（公開） | OK | OK | OK | OK | OK |
| GET（trash） | 404 | 404 | 僅自己 | OK | OK |
| GET（edit context） | 403 | 403 | 僅自己 | OK | OK |
| UPDATE | 403 | 403 | 僅自己 | OK | OK |
| DELETE（trash） | 403 | 403 | 僅自己 | OK | OK |
| DELETE（force） | 403 | 403 | 僅自己 | OK | OK |

## 2. 各操作內部邏輯

### 2.1 CREATE（上傳媒體）

**端點**：`POST /wp/v2/media`

#### 權限檢查

1. 檢查用戶是否已認證 → 未認證回傳 `401`
2. 檢查 `upload_files` 能力 → Subscriber/Contributor 回傳 `403`
3. 若指定 `post`（父文章）：
   - 檢查父文章是否存在 → 不存在回傳 `404`
   - 檢查父文章類型 → revision/attachment 類型被拒絕作為父文章
   - 檢查 `edit_post` 能力 → 無權限回傳 `403`
4. 若指定 `author` 為他人：
   - 檢查 `edit_others_posts` 能力 → 僅 Editor+ 可指定他人為上傳者
   - Author 指定他人 → 回傳 `403`

#### 輸入驗證

1. **檔案必填**：需提供 `Content-Type` 及 `Content-Disposition` 標頭，未提供回傳 `400`
2. **MIME 驗證**：透過 `get_allowed_mime_types()` 驗證
   - 被拒絕的類型：`.exe`（`application/x-msdownload`）、`.php`（`application/x-httpd-php`）等
   - 允許的類型：`image/jpeg`、`image/png`、`image/gif`、`image/webp`、`video/mp4`、`audio/mpeg`、`application/pdf` 等
3. **檔案大小**：依據伺服器 `upload_max_filesize` 設定檢查，超過回傳 `400`
4. **可選 MD5 驗證**：若提供 `Content-MD5` 標頭，驗證檔案完整性
5. **alt_text**：透過 `sanitize_text_field()` 消毒
6. **title**：若未提供，自動從 EXIF/IPTC 或檔案名稱填入

#### 商業邏輯

上傳流程依序執行：

1. `wp_handle_upload()` — 將檔案存入 `wp-content/uploads/YYYY/MM/` 目錄
2. `wp_insert_attachment()` — 建立 attachment 類型的文章記錄（status 為 `inherit`）
3. EXIF/IPTC 後設資料萃取 — 自動讀取圖片中繼資訊
4. `_wp_attachment_image_alt` meta — 儲存 alt_text 至 post_meta
5. `wp_generate_attachment_metadata()` — 產生所有子尺寸：
   - `thumbnail`（150x150，裁切）
   - `medium`（最大 300px）
   - `large`（最大 1024px）
   - `full`（原始尺寸）
6. Slug 自動生成 — 從檔案名稱產生，重複時自動加數字後綴（如 `photo-2`）
7. 回傳 `201 Created`

#### 副作用

- 實體檔案寫入磁碟（原檔 + 所有子尺寸）
- `wp_posts` 表新增一筆 `post_type = attachment` 記錄
- `wp_postmeta` 表新增 `_wp_attached_file`、`_wp_attachment_metadata`、`_wp_attachment_image_alt` 等
- 觸發 `add_attachment` action hook

### 2.2 LIST（媒體列表）

**端點**：`GET /wp/v2/media`

#### 權限檢查

1. 公開查詢（未認證）：僅回傳 `status = inherit` 的媒體
2. 篩選 `status = trash`：需認證，Author 僅見自己的，Editor+ 可見全部
3. `context = edit`：需認證且有 `edit_post` 權限
4. Author 使用 `edit` context：僅回傳自己的媒體

#### 輸入驗證

| 參數 | 預設值 | 驗證規則 |
|------|--------|----------|
| page | 1 | >= 1 |
| per_page | 10 | 1-100，超過 100 回傳 `400` |
| offset | 0 | >= 0 |
| media_type | - | 限 `image`/`audio`/`video`/`application` |
| mime_type | - | 有效的 MIME 類型字串 |
| author | - | 有效用戶 ID |
| author_exclude | - | 有效用戶 ID |
| search | - | 包含檔案名稱在搜尋範圍內 |
| orderby | `date` | 限 `date`/`title`/`modified`/`id`/`slug`/`include`/`relevance`/`include_slugs`/`author`/`parent` |
| order | `desc` | 限 `asc`/`desc` |
| after/before | - | ISO 8601 日期格式 |
| include/exclude | - | 媒體 ID 陣列 |
| parent | - | 文章 ID；`0` 表示未附加的媒體 |
| slug | - | slug 陣列 |
| status | `inherit` | 限 `inherit`/`private`/`trash` |

#### 商業邏輯

1. 組建 `WP_Query` 查詢，`post_type = attachment`
2. 預設 `post_status = inherit`（公開已發布），依日期降序排列
3. 套用篩選條件組合查詢
4. 結果序列化為 JSON

#### 副作用

- 無（純讀取操作）
- 回應標頭包含 `X-WP-Total`（總筆數）與 `X-WP-TotalPages`（總頁數）

### 2.3 GET（取得單一媒體）

**端點**：`GET /wp/v2/media/{id}`

#### 權限檢查

1. `status = inherit`（公開媒體）：任何人可查看，無需認證
2. `status = trash`：
   - 上傳者可查看自己的 → OK
   - Editor+ 可查看所有人的 → OK
   - 其他 Author 或未認證 → 回傳 `404`（非 403，避免資訊洩漏）
3. `context = edit`：需 `edit_post` 能力
   - 未認證 → `401`
   - 非上傳者的 Author → `403`

#### 輸入驗證

1. 媒體 ID 必須存在 → 不存在回傳 `404`
2. `context` 參數：限 `view`/`edit`/`embed`

#### 商業邏輯

依 context 回傳不同欄位集合：

| 欄位 | view | edit | embed |
|------|------|------|-------|
| id, date, slug, type, link | O | O | O |
| title (rendered) | O | O | O |
| title (raw) | - | O | - |
| author, alt_text, caption (rendered) | O | O | O |
| caption (raw) | - | O | - |
| media_type, mime_type | O | O | O |
| media_details, source_url | O | O | O |
| description (rendered) | O | O | - |
| description (raw) | - | O | - |
| comment_status, ping_status | O | O | - |
| post, meta | O | O | - |
| date_gmt, guid, modified, modified_gmt | O | O | - |

`media_details` 結構（圖片）包含：
- `width`、`height`、`file`、`filesize`
- `sizes`：每個子尺寸含 `file`、`width`、`height`、`mime_type`、`source_url`
- `image_meta`：EXIF 資訊（aperture、camera、focal_length 等）

#### 副作用

- 無（純讀取操作）

### 2.4 UPDATE（更新媒體）

**端點**：`POST /wp/v2/media/{id}` 或 `PUT /wp/v2/media/{id}`

#### 權限檢查

1. 檢查用戶是否已認證 → 未認證回傳 `401`
2. 檢查 `edit_post` 能力：
   - 上傳者本人 → OK
   - Editor+ → OK
   - 其他 Author → 回傳 `403`
   - Subscriber/Contributor → 回傳 `403`
3. 若更新 `author` 為他人：
   - 需 `edit_others_posts` 能力 → 僅 Editor+ 可操作
   - Author 嘗試變更 → 回傳 `403`

#### 輸入驗證

1. 媒體 ID 必須存在 → 不存在回傳 `404`
2. 可更新欄位：`title`、`alt_text`、`caption`、`description`、`post`（re-attach/detach=0）、`comment_status`、`ping_status`、`slug`、`author`（Editor+ only）、`meta`

#### 商業邏輯

1. 透過 `wp_update_post()` 更新 `wp_posts` 記錄
2. `alt_text` 透過 `update_post_meta('_wp_attachment_image_alt', ...)` 更新
3. `modified` / `modified_gmt` 自動更新為當前時間
4. 變更 `post` 欄位可實現 re-attach 或 detach（設為 0）

#### 副作用

- `wp_posts` 表更新相應記錄
- `wp_postmeta` 表可能更新 `_wp_attachment_image_alt` 及自訂 meta
- 觸發 `edit_attachment` action hook

### 2.5 DELETE（刪除媒體）

**端點**：`DELETE /wp/v2/media/{id}` 或 `DELETE /wp/v2/media/{id}?force=true`

#### 權限檢查

1. 檢查用戶是否已認證 → 未認證回傳 `401`
2. 檢查 `delete_post` 能力：
   - 上傳者本人 → OK
   - Editor+ → OK
   - 其他 Author → 回傳 `403`
   - Subscriber/Contributor → 回傳 `403`

#### 輸入驗證

1. 媒體 ID 必須存在 → 不存在回傳 `404`
2. `force` 參數：布林值，預設為 `false`

#### 商業邏輯

**不帶 force=true（預設）— 移至回收桶：**
1. `wp_trash_post()` 將 status 變更為 `trash`
2. 回傳含 `status: "trash"` 的媒體物件

**帶 force=true — 永久刪除：**
1. `wp_delete_attachment()` 執行永久刪除
2. 移除 `wp_posts` 記錄
3. 移除所有關聯的 `wp_postmeta` 記錄
4. 移除實體檔案（原檔 + 所有子尺寸，如 thumbnail、medium、large）
5. 父文章不受影響

#### 副作用

- 回收桶：`wp_posts.post_status` 更新為 `trash`
- 永久刪除：
  - `wp_posts` 表刪除記錄
  - `wp_postmeta` 表刪除所有關聯 meta
  - 磁碟上的實體檔案及所有子尺寸被刪除
  - 觸發 `delete_attachment` action hook
  - 父文章（若有附加）不受影響

### 2.6 進階操作（未納入 Feature 規格）

| 操作 | 端點 | 說明 |
|------|------|------|
| 編輯圖片 | `POST /wp/v2/media/{id}/edit` | 裁切/旋轉/翻轉 |
| 後處理 | `POST /wp/v2/media/{id}/post-process` | 重新生成縮圖 |
| 側載 | `POST /wp/v2/media/{id}/sideload` | 從 URL 下載並附加 |

## 3. 回應格式

### 成功回應

| 操作 | HTTP 狀態碼 | 回應內容 |
|------|------------|----------|
| CREATE | `201 Created` | 完整媒體物件（含 Location 標頭） |
| LIST | `200 OK` | 媒體物件陣列 + `X-WP-Total` / `X-WP-TotalPages` 標頭 |
| GET | `200 OK` | 單一媒體物件 |
| UPDATE | `200 OK` | 更新後的媒體物件 |
| DELETE（trash） | `200 OK` | 含 `status: "trash"` 的媒體物件 |
| DELETE（force） | `200 OK` | `{ "deleted": true, "previous": { ... } }` |

### 錯誤回應

| 情境 | HTTP 狀態碼 | 錯誤碼 |
|------|------------|--------|
| 未認證 | `401` | `rest_not_logged_in` |
| 無權限 | `403` | `rest_cannot_create` / `rest_cannot_edit` / `rest_cannot_delete` |
| 不存在 | `404` | `rest_post_invalid_id` |
| 檔案類型不允許 | `400` | `rest_upload_file_type_not_allowed` |
| 檔案大小超限 | `400` | `rest_upload_file_too_big` |
| 缺少檔案 | `400` | `rest_upload_no_data` |
| per_page 超限 | `400` | `rest_invalid_param` |

## 4. 與 Feature 規格的差異

| 項目 | WordPress Core 實際行為 | Feature 規格簡化 |
|------|------------------------|-----------------|
| 父文章類型限制 | revision/attachment 被拒絕作為父文章 | Feature 僅測試不存在文章的情境 |
| MD5 驗證 | 支援 Content-MD5 標頭驗證檔案完整性 | Feature 未涵蓋 |
| EXIF/IPTC 萃取 | 自動從圖片萃取 title 及 image_meta | Feature 未驗證自動填入邏輯 |
| Content-Disposition 標頭 | 必須提供以指定檔案名稱 | Feature 以高階步驟「上傳檔案」帶過 |
| 進階端點 | edit（裁切/旋轉）、post-process、sideload | Feature 完全未涵蓋 |
| Slug 去重機制 | 基於 `wp_unique_post_slug()` 自動遞增 | Feature 僅測試 `-2` 後綴情境 |
| 多尺寸生成細節 | 依佈景主題定義的 image sizes 生成 | Feature 僅驗證 thumbnail/medium/full 存在 |
| Trash 狀態媒體的 GET | 非擁有者看到 `404`（非 `403`） | Feature 正確反映此行為 |
