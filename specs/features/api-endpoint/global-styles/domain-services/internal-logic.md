> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 全域樣式 (Global Styles) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-global-styles-controller.php`
>
> 全域樣式儲存於 `wp_global_styles` 自訂 post type 中，以 JSON 格式記錄網站的佈景主題樣式與設定。

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [取得全域樣式 (GET)](#21-取得全域樣式-get)
   - 2.2 [更新全域樣式 (UPDATE)](#22-更新全域樣式-update)
   - 2.3 [取得佈景主題樣式 (GET THEME)](#23-取得佈景主題樣式-get-theme)
   - 2.4 [取得樣式變體 (GET VARIATIONS)](#24-取得樣式變體-get-variations)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

### 各角色 x 操作能力對照表

| 操作 / 能力 | Subscriber | Contributor | Author | Editor | Administrator |
|-------------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 取得全域樣式 | -- | -- | -- | -- | OK |
| 更新全域樣式 | -- | -- | -- | -- | OK |
| 取得佈景主題樣式 | -- | -- | -- | -- | OK |
| 取得樣式變體 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `edit_theme_options` | 所有全域樣式操作的基礎權限（僅 Administrator 擁有） |

### Batch 操作

- **全域樣式不支援 Batch 操作**。

---

## 2. 各操作內部邏輯

### 2.1 取得全域樣式 (GET)

**端點**：`GET /wp/v2/global-styles/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。必須為已存在的 `wp_global_styles` post ID，否則回傳 404（`global styles not found`）。 |
| context | 選填。`view`（預設）/ `edit`。 |

#### 商業邏輯

1. 透過 post ID 讀取 `wp_global_styles` 類型的文章。
2. 從 `post_content` 解碼 JSON 內容。
3. 使用 `WP_Theme_JSON` 物件以 `'custom'` origin 解析配置。
4. 將 `styles` 與 `settings` 分別提取為回應欄位。
5. `title` 來自 post 的 `post_title`。

#### 副作用

- 無。

---

### 2.2 更新全域樣式 (UPDATE)

**端點**：`POST /wp/v2/global-styles/{id}` 或 `PUT /wp/v2/global-styles/{id}` 或 `PATCH /wp/v2/global-styles/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。必須為已存在的 `wp_global_styles` post ID，否則回傳 404。 |
| styles | 選填。nullable 物件。 |
| settings | 選填。nullable 物件。 |

##### 自訂 CSS 安全驗證

- 自訂 CSS 中不得包含 `<` 字元（防止 XSS）。
- 不得包含 `</style` 標籤（防止 XSS 注入）。
- 違反上述規則回傳驗證錯誤。

#### 商業邏輯

1. 讀取現有的 `post_content` JSON 配置。
2. 將新的 `styles` 和 `settings` 透過 `array_merge` 合併至現有配置。
3. 設定 `WP_Theme_JSON::LATEST_SCHEMA` 版本號（`version` 欄位）。
4. JSON 編碼時使用以下旗標確保安全與可讀性：
   - `JSON_UNESCAPED_SLASHES` — 不轉義斜線
   - `JSON_HEX_TAG` — 將 `<` / `>` 轉為 Unicode
   - `JSON_HEX_AMP` — 將 `&` 轉為 Unicode
5. 將編碼後的 JSON 寫入 `post_content`。
6. 呼叫 `wp_update_post` 更新文章。

#### 副作用

| 階段 | 事件 | 說明 |
|------|------|------|
| 後 | 自動建立 revision | `wp_update_post` 內部自動建立修訂版本 |
| 後 | 佈景主題快取清除 | 相關佈景主題 JSON 快取被清除 |

- 回傳 HTTP **200 OK**，包含更新後的完整全域樣式物件。

---

### 2.3 取得佈景主題樣式 (GET THEME)

**端點**：`GET /wp/v2/global-styles/themes/{stylesheet}`

#### 商業邏輯

- 透過 `WP_Theme_JSON_Resolver::get_merged_data('theme')` 回傳合併後的佈景主題資料。
- 僅包含佈景主題層級（theme origin）的樣式與設定，不含使用者自訂。

---

### 2.4 取得樣式變體 (GET VARIATIONS)

**端點**：`GET /wp/v2/global-styles/themes/{stylesheet}/variations`

#### 商業邏輯

- 從佈景主題目錄中讀取樣式變體（style variations）。
- 回傳佈景主題提供的所有預設樣式變體。

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位 | 型別 | view | edit | 說明 |
|------|------|:----:|:----:|------|
| id | integer | OK | OK | 全域樣式 post ID（唯讀） |
| title | object | OK | OK | `{raw, rendered}` — 全域樣式標題 |
| styles | object (nullable) | OK | OK | 樣式配置物件 |
| settings | object (nullable) | OK | OK | 設定配置物件 |

### styles 物件結構（部分）

```json
{
  "color": {
    "background": "#ffffff",
    "text": "#000000"
  },
  "typography": {
    "fontSize": "16px"
  },
  "css": "..."
}
```

### settings 物件結構（部分）

```json
{
  "color": {
    "custom": true,
    "link": true
  },
  "typography": {
    "customFontSize": true
  }
}
```

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案**尚未覆蓋**的項目：

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | 自訂 CSS 安全驗證 | 更新時檢查 CSS 中不含 `<` 字元及 `</style` 標籤 | **未測試** |
| G-02 | JSON 編碼旗標 | 使用 `JSON_UNESCAPED_SLASHES`、`JSON_HEX_TAG`、`JSON_HEX_AMP` | **未測試** |
| G-03 | array_merge 合併行為 | 新的 styles/settings 與現有配置透過 array_merge 合併 | **未測試**（僅驗證更新後不為空） |
| G-04 | Schema 版本號 | 更新時自動設定 `WP_Theme_JSON::LATEST_SCHEMA` 版本 | **未測試** |
| G-05 | 自動建立 revision | 更新後自動建立修訂版本 | **未測試**（revision 端點另有測試） |
| G-06 | 取得佈景主題樣式端點 | `GET /wp/v2/global-styles/themes/{stylesheet}` | **未覆蓋**（Feature 檔案中無此端點） |
| G-07 | 取得樣式變體端點 | `GET /wp/v2/global-styles/themes/{stylesheet}/variations` | **未覆蓋**（Feature 檔案中無此端點） |
| G-08 | Batch 操作禁用 | 全域樣式明確禁用 batch 操作 | **未測試** |
| G-09 | WP_Theme_JSON origin | 以 `'custom'` origin 解析 post_content 中的 JSON | **未測試** |
| G-10 | title.raw 欄位 | edit context 可取得 title 的 raw 值 | **未驗證** raw 值 |
