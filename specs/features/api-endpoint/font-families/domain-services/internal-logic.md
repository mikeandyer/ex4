> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 字型家族 (Font Families) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-font-families-controller.php`
>
> 字型家族儲存為 `wp_font_family` 自訂 post type，包含完整的 CRUD 操作。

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

| 操作 / 能力 | Subscriber | Contributor | Author | Editor | Administrator |
|-------------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 列出字型家族 | -- | OK | OK | OK | OK |
| 取得字型家族 | -- | OK | OK | OK | OK |
| 建立字型家族 | -- | -- | -- | -- | OK |
| 更新字型家族 | -- | -- | -- | -- | OK |
| 刪除字型家族 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `read`（post type 的 read 權限） | 列表與讀取操作（Contributor+ 擁有） |
| `edit_theme_options` | 建立、更新、刪除操作（僅 Administrator 擁有） |

---

## 2. 各操作內部邏輯

### 2.1 建立 (CREATE)

**端點**：`POST /wp/v2/font-families`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| font_family_settings | 必填。**JSON 字串**（為了支援 multipart/form-data 相容性）。缺少回傳 `font_family_settings is required`。 |
| font_family_settings.name | 必填。缺少回傳 `name is required`。 |
| font_family_settings.slug | 必填。缺少回傳 `slug is required`。 |
| font_family_settings.fontFamily | 必填。缺少回傳 `fontFamily is required`。 |
| font_family_settings.preview | 選填。預覽圖片 URL。 |
| theme_json_version | 選填。整數，有效值為 2 或 3，預設 3。 |

##### Schema 驗證

- `font_family_settings` 的 JSON 內容會依據 theme.json v3 schema 進行驗證。

##### Slug 唯一性

- 透過 `WP_Query` 查詢 `wp_font_family` post type 中是否已存在相同 `slug`。
- 若 slug 重複，回傳錯誤（`slug already exists`）。

#### 商業邏輯

1. 解析 `font_family_settings` JSON 字串。
2. 建立 `wp_font_family` post：
   - `post_title` = `name`
   - `post_name` = `slug`
   - `post_content` = JSON 編碼的 settings（**移除 name 與 slug 後**的剩餘設定）
   - `post_status` = `publish`
3. `theme_json_version` 預設為 3。

#### 副作用

- 回傳 HTTP **201 Created**。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/font-families/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `read` 能力（Contributor+），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。必須為已存在的 `wp_font_family` post ID，否則回傳 404（`font family not found`）。 |
| context | 選填。`view`（預設）/ `edit` / `embed`。 |

#### 商業邏輯

1. 透過 post ID 取得 `wp_font_family` post。
2. 從 `post_content` 解碼 JSON，加上 `post_title`（name）與 `post_name`（slug）組裝 `font_family_settings`。
3. 查詢子 post（`wp_font_face` 類型，`post_parent` 為此字型家族 ID），組裝 `font_faces` 陣列。
4. 若無字型面，`font_faces` 為空陣列。

#### 副作用

- 無。

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/font-families/{id}` 或 `PUT /wp/v2/font-families/{id}` 或 `PATCH /wp/v2/font-families/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。必須為已存在的 `wp_font_family` post ID，否則回傳 404。 |
| font_family_settings | 選填。JSON 字串。 |

##### Slug 不可變更

- `slug` 建立後不可透過更新修改。嘗試變更 slug 回傳錯誤（`slug is immutable`）。

##### 可更新欄位

- `name` — 字型家族名稱
- `fontFamily` — CSS font-family 值
- `preview` — 預覽圖片 URL

#### 商業邏輯

1. **部分更新**：僅更新請求中提供的欄位，未提供的欄位保持不變。
2. 更新 `post_title`（若 name 變更）。
3. 更新 `post_content`（合併新的 settings）。

#### 副作用

- 回傳 HTTP **200 OK**。

---

### 2.4 刪除 (DELETE)

**端點**：`DELETE /wp/v2/font-families/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。必須為已存在的 `wp_font_family` post ID，否則回傳 404。 |
| force | **必須為 `true`**。字型家族不支援回收桶（trash）。未帶 `force=true` 或 `force=false` 回傳錯誤（`font families do not support trashing`）。 |

#### 商業邏輯

1. 取得字型家族的完整資料作為 `previous` 快照。
2. **連帶刪除（CASCADE）**：刪除所有子 `wp_font_face` post（即所有關聯的字型面）。
3. 呼叫 `wp_delete_post($id, true)` 永久刪除字型家族本體。

#### 副作用

- 連帶刪除所有子字型面 post 及其相關 meta。
- 回傳 `{ "deleted": true, "previous": { ... } }`。

---

### 2.5 列表 (LIST)

**端點**：`GET /wp/v2/font-families`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `read` 能力（Contributor+），否則回傳 403。

#### 輸入驗證

| 參數 | 型別 | 預設值 | 說明 |
|------|------|--------|------|
| page | integer | 1 | 頁碼 |
| per_page | integer | 10 | 每頁筆數 |
| include | array[integer] | -- | 僅包含指定 ID |
| exclude | array[integer] | -- | 排除指定 ID |
| orderby | string | `id` | 僅支援 `id` 或 `include` |
| order | string | `desc` | `asc` / `desc` |

#### 商業邏輯

1. 查詢 `wp_font_family` post type，`post_status=publish`。
2. **不支援** search、date、author 等標準查詢參數。
3. `orderby` 僅支援 `id` 和 `include`。
4. 每個字型家族回應中包含 `font_faces` 陣列（子字型面的 ID 列表）。
5. 若無字型家族，回傳空陣列。

#### 副作用

- 設定回應 header：`X-WP-Total`、`X-WP-TotalPages`。

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位 | 型別 | view | edit | embed | 說明 |
|------|------|:----:|:----:|:-----:|------|
| id | integer | OK | OK | OK | 字型家族 post ID |
| theme_json_version | integer | OK | OK | OK | Theme JSON 版本（2 或 3） |
| font_faces | array | OK | OK | OK | 子字型面列表 |
| font_family_settings | object | OK | OK | OK | 字型家族設定 |

### font_family_settings 物件結構

```json
{
  "name": "Open Sans",
  "slug": "open-sans",
  "fontFamily": "'Open Sans', sans-serif",
  "preview": "https://example.com/preview.png"
}
```

### 儲存結構

| WordPress 欄位 | 對應內容 |
|----------------|---------|
| `post_title` | name |
| `post_name` | slug |
| `post_content` | JSON（fontFamily, preview 等，不含 name/slug） |
| `post_status` | publish |

### Delete 回應格式

```json
{
  "deleted": true,
  "previous": {
    "id": 123,
    "theme_json_version": 3,
    "font_faces": [],
    "font_family_settings": {
      "name": "Open Sans",
      "slug": "open-sans",
      "fontFamily": "'Open Sans', sans-serif"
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
| G-01 | font_family_settings 為 JSON 字串 | 為了支援 multipart/form-data，font_family_settings 必須為 JSON 字串而非物件 | **未測試**傳入非 JSON 字串的情況 |
| G-02 | theme.json v3 schema 驗證 | font_family_settings 內容依據 theme.json v3 schema 驗證 | **未測試** schema 驗證失敗場景 |
| G-03 | post_content 儲存結構 | name 與 slug 從 JSON 中移除，分別存入 post_title 與 post_name | **未測試**底層儲存結構 |
| G-04 | slug 唯一性檢查機制 | 透過 WP_Query 查詢 wp_font_family post type 檢查重複 | 已測試 slug 重複場景 |
| G-05 | theme_json_version 有效值 | 僅接受 2 或 3 | **未測試**無效版本號 |
| G-06 | 不支援 search/date 查詢 | LIST 操作不支援 search、date、author 等參數 | **未測試**（僅測試 orderby 和 include） |
| G-07 | font_faces 回應結構 | 回應中 font_faces 為子 post 的完整或簡化表示 | 已測試 font_faces 數量 |
| G-08 | 回應 Headers | `X-WP-Total`、`X-WP-TotalPages` | 已測試 total / total_pages 值 |
| G-09 | 刪除回應的 previous 結構 | force=true 時回傳 `{deleted: true, previous: {...}}` | 已測試 deleted=true，但**未驗證 previous 結構** |
| G-10 | Author 的列表權限 | Author 具備 read 能力可列出字型家族 | 已測試 Author 可查詢 |
