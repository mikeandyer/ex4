> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 字型面 (Font Faces) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-font-faces-controller.php`
>
> 字型面儲存為 `wp_font_face` 自訂 post type，作為字型家族的子資源。**不支援更新操作**，如需修改必須刪除後重新建立。

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [建立 (CREATE)](#21-建立-create)
   - 2.2 [讀取 (GET)](#22-讀取-get)
   - 2.3 [刪除 (DELETE)](#24-刪除-delete)
   - 2.4 [列表 (LIST)](#25-列表-list)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

### 各角色 x 操作能力對照表

| 操作 / 能力 | Subscriber | Contributor | Author | Editor | Administrator |
|-------------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 列出字型面 | -- | OK | OK | OK | OK |
| 取得字型面 | -- | OK | OK | OK | OK |
| 建立字型面 | -- | -- | -- | -- | OK |
| 更新字型面 | -- | -- | -- | -- | -- (不支援) |
| 刪除字型面 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `read`（post type 的 read 權限） | 列表與讀取操作（Contributor+ 擁有） |
| `edit_theme_options` | 建立與刪除操作（僅 Administrator 擁有） |

### Batch 操作

- **字型面不支援 Batch 操作**。

---

## 2. 各操作內部邏輯

### 2.1 建立 (CREATE)

**端點**：`POST /wp/v2/font-families/{font_family_id}/font-faces`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| font_family_id | 必填（路徑參數）。父字型家族必須存在，否則回傳 404（`font family not found`）。 |
| font_face_settings | 必填。**JSON 字串**。缺少回傳 `font_face_settings is required`。 |
| font_face_settings.fontFamily | 必填。缺少回傳 `fontFamily is required`。 |
| font_face_settings.src | 必填。字串或字串陣列（支援多個來源檔案）。缺少回傳 `src is required`。 |
| font_face_settings.fontStyle | 選填。如 `normal`、`italic`、`oblique`。 |
| font_face_settings.fontWeight | 選填。如 `400`、`700`、`100 900`（範圍）。 |
| font_face_settings.fontDisplay | 選填。如 `auto`、`block`、`swap`、`fallback`、`optional`。 |
| font_face_settings.fontStretch | 選填。如 `normal`、`condensed`、`expanded`。 |
| font_face_settings.unicodeRange | 選填。如 `U+0-FF`。 |
| font_face_settings.preview | 選填。預覽圖片 URL。 |

##### Schema 驗證

- `font_face_settings` 的 JSON 內容會依據 theme.json v3 schema 進行驗證。

##### 重複偵測

- 透過 slug 進行重複偵測。slug 由 `fontFamily`、`fontStyle`、`fontWeight`、`unicodeRange` 等屬性組合生成。
- 若同一父字型家族下已存在相同 slug 的字型面，建立操作會失敗。

##### 檔案上傳

- 支援透過 multipart/form-data 上傳字型檔案。
- 使用 `wp_handle_upload` 處理上傳，包含字型 MIME 類型驗證。
- 上傳的檔案移至 WordPress 的 `fonts` 目錄。
- 檔案路徑儲存為 `_wp_font_face_file` post meta。

#### 商業邏輯

1. 解析 `font_face_settings` JSON 字串。
2. 建立 `wp_font_face` post：
   - `post_parent` = 父字型家族的 post ID
   - `post_title` = 由 settings 組合生成的標題
   - `post_name` = 由 settings 組合生成的 slug
   - `post_content` = JSON 編碼的 settings
   - `post_status` = `publish`
3. 若有上傳檔案，儲存 `_wp_font_face_file` meta。

#### 副作用

- 若有檔案上傳，檔案移至 fonts 目錄。
- 回傳 HTTP **201 Created**。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/font-families/{font_family_id}/font-faces/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `read` 能力（Contributor+），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| font_family_id | 必填。父字型家族必須存在，否則回傳 404（`font family not found`）。 |
| id | 必填。字型面必須存在，否則回傳 404（`font face not found`）。 |
| context | 選填。`view`（預設）/ `edit` / `embed`。 |

##### 跨家族存取阻擋

- 字型面的 `post_parent` 必須匹配 URL 中的 `font_family_id`。
- 若字型面存在但不屬於指定的父字型家族，回傳 404（`font face not found`），而非 403，避免洩露資源存在資訊。

#### 商業邏輯

1. 驗證父字型家族存在。
2. 取得字型面 post 物件。
3. 檢查 `post_parent` 是否匹配 `font_family_id`。
4. 從 `post_content` 解碼 JSON，組裝 `font_face_settings`。

#### 副作用

- 無。

---

### 2.3 刪除 (DELETE)

**端點**：`DELETE /wp/v2/font-families/{font_family_id}/font-faces/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| font_family_id | 必填。父字型家族必須存在，否則回傳 404。 |
| id | 必填。字型面必須存在且屬於指定父字型家族，否則回傳 404。 |
| force | **必須為 `true`**。字型面不支援回收桶。未帶 `force=true` 回傳錯誤（`font faces do not support trashing`）。 |

#### 商業邏輯

1. 驗證父字型家族存在。
2. 驗證字型面存在且 `post_parent` 匹配。
3. 呼叫 `wp_delete_post($id, true)` 永久刪除。
4. **隔離性**：刪除一個字型面不影響同字型家族下的其他字型面（sibling font faces unaffected）。

#### 副作用

- 刪除相關的 post meta（包含 `_wp_font_face_file`）。
- 回傳 `{ "deleted": true, "previous": { ... } }`。

---

### 2.4 列表 (LIST)

**端點**：`GET /wp/v2/font-families/{font_family_id}/font-faces`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `read` 能力（Contributor+），否則回傳 403。

#### 輸入驗證

| 參數 | 型別 | 預設值 | 說明 |
|------|------|--------|------|
| font_family_id | integer | -- | 必填。父字型家族 ID，必須存在。 |
| page | integer | 1 | 頁碼 |
| per_page | integer | 10 | 每頁筆數 |
| include | array[integer] | -- | 僅包含指定 ID |
| exclude | array[integer] | -- | 排除指定 ID |
| orderby | string | `id` | 僅支援 `id` 或 `include` |
| order | string | `desc` | `asc` / `desc` |

#### 商業邏輯

1. 驗證父字型家族存在，否則回傳 404。
2. 查詢 `wp_font_face` post type，`post_parent` 為指定的父字型家族 ID。
3. **範圍隔離**：僅回傳屬於指定父字型家族的字型面，不同字型家族的字型面互不影響。
4. 不支援 search、date 等標準查詢參數。
5. 若無字型面，回傳空陣列。

#### 副作用

- 設定回應 header：`X-WP-Total`、`X-WP-TotalPages`。

---

### 不支援的操作

- **UPDATE 不支援**。字型面沒有更新端點（`PUT`/`PATCH` 回傳 405 Method Not Allowed）。
- 如需修改字型面，必須刪除後重新建立。
- **Batch 操作不支援**。

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位 | 型別 | view | edit | embed | 說明 |
|------|------|:----:|:----:|:-----:|------|
| id | integer | OK | OK | OK | 字型面 post ID |
| parent | integer | OK | OK | OK | 父字型家族 post ID |
| theme_json_version | integer | OK | OK | OK | Theme JSON 版本 |
| font_face_settings | object | OK | OK | OK | 字型面設定 |

### font_face_settings 物件結構

```json
{
  "fontFamily": "Open Sans",
  "src": "https://example.com/os-400.woff2",
  "fontStyle": "normal",
  "fontWeight": "400",
  "fontDisplay": "swap",
  "fontStretch": "normal",
  "unicodeRange": "U+0-FF",
  "preview": "https://example.com/preview.png"
}
```

### src 欄位

`src` 可為單一字串或字串陣列（多來源）：

```json
{
  "src": "https://example.com/font.woff2"
}
```

或

```json
{
  "src": [
    "https://example.com/font.woff2",
    "https://example.com/font.woff"
  ]
}
```

### Delete 回應格式

```json
{
  "deleted": true,
  "previous": {
    "id": 456,
    "parent": 123,
    "theme_json_version": 3,
    "font_face_settings": {
      "fontFamily": "Open Sans",
      "src": "https://example.com/os-400.woff2",
      "fontStyle": "normal",
      "fontWeight": "400"
    }
  }
}
```

### List 回應 Header

| Header | 說明 |
|--------|------|
| X-WP-Total | 符合條件的總筆數 |
| X-WP-TotalPages | 總頁數 |

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案**尚未覆蓋**的項目：

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | 重複偵測 | 透過 slug 偵測重複字型面（同一父字型家族下） | **未測試**重複建立場景 |
| G-02 | 檔案上傳 | 支援 multipart/form-data 上傳字型檔案，含 MIME 驗證 | **未測試**檔案上傳場景 |
| G-03 | _wp_font_face_file meta | 上傳檔案路徑儲存為 post meta | **未測試** |
| G-04 | fonts 目錄 | 上傳的字型檔案移至 WordPress fonts 目錄 | **未測試** |
| G-05 | src 陣列格式 | src 可為字串或字串陣列 | **未測試**陣列格式的 src |
| G-06 | theme.json v3 schema 驗證 | font_face_settings 依據 theme.json v3 schema 驗證 | **未測試** schema 驗證失敗場景 |
| G-07 | UPDATE 不支援 | PUT/PATCH 回傳 405 Method Not Allowed | **未測試**（Feature 中僅在註解中提及） |
| G-08 | Batch 操作禁用 | 字型面明確禁用 batch 操作 | **未測試** |
| G-09 | 跨家族存取 | 嘗試透過錯誤的父字型家族 ID 存取字型面回傳 404 | 已測試（GET 有測試歸屬性） |
| G-10 | 刪除回應的 previous 結構 | force=true 時回傳 `{deleted: true, previous: {...}}` | 已測試 deleted=true，但**未驗證 previous 結構** |
| G-11 | 回應 Headers | `X-WP-Total`、`X-WP-TotalPages` | 已測試 total / total_pages 值 |
| G-12 | Editor 的建立/刪除權限 | Editor 不具備 `edit_theme_options`，無法建立或刪除 | 已測試 Editor 被拒絕（建立），但**刪除時僅測試 Contributor 和 Subscriber** |
