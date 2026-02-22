> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 字型集合 (Font Collections) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-font-collections-controller.php`
>
> 此控制器為**唯讀**端點，僅提供 List 與 Get 操作。字型集合透過 `WP_Font_Library` 在 PHP 中註冊，不支援透過 REST API 建立、更新或刪除。

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [列表 (LIST)](#21-列表-list)
   - 2.2 [讀取 (GET)](#22-讀取-get)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

### 各角色 x 操作能力對照表

| 操作 / 能力 | Subscriber | Contributor | Author | Editor | Administrator |
|-------------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 列出字型集合 | -- | -- | -- | -- | OK |
| 取得字型集合 | -- | -- | -- | -- | OK |
| 建立字型集合 | -- | -- | -- | -- | -- (不支援) |
| 更新字型集合 | -- | -- | -- | -- | -- (不支援) |
| 刪除字型集合 | -- | -- | -- | -- | -- (不支援) |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `edit_theme_options` | 所有字型集合操作的基礎權限（僅 Administrator 擁有） |

---

## 2. 各操作內部邏輯

### 2.1 列表 (LIST)

**端點**：`GET /wp/v2/font-collections`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 參數 | 型別 | 預設值 | 說明 |
|------|------|--------|------|
| page | integer | 1 | 頁碼（1-based） |
| per_page | integer | 10 | 每頁筆數 |

#### 商業邏輯

1. 透過 `WP_Font_Library::get_instance()->get_font_collections()` 取得所有已註冊的字型集合。
2. 字型集合存在於記憶體中（非資料庫），是透過 PHP 程式碼或外掛註冊的。
3. **記憶體內分頁**：使用 `array_slice()` 對完整結果進行分頁，非資料庫層級分頁。
4. 計算 total 與 total_pages。
5. 若無已註冊的字型集合，回傳空陣列。

#### 副作用

- 設定回應 header：`X-WP-Total`（總筆數）、`X-WP-TotalPages`（總頁數）。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/font-collections/{slug}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| slug | 必填。必須為已註冊的字型集合 slug，否則回傳 404（`font collection not found`）。 |

#### 商業邏輯

1. 透過 slug 在已註冊的字型集合中查找。
2. 若集合存在，載入其完整資料（包含 font_families 與 categories）。
3. 字型集合的 `font_families` 可以來自：
   - 內嵌定義（直接在註冊時提供）。
   - 外部 JSON 檔案路徑。
4. `categories` 提供字型的分類標籤，用於前端篩選。

#### 副作用

- 無。

---

### 不支援的操作

以下操作回傳 **405 Method Not Allowed**：

- `POST /wp/v2/font-collections` — 建立
- `PUT/PATCH /wp/v2/font-collections/{slug}` — 更新
- `DELETE /wp/v2/font-collections/{slug}` — 刪除

字型集合只能透過 PHP 程式碼（`wp_register_font_collection()`）或外掛註冊。

---

## 3. 回應格式

### 各欄位總覽

| 欄位 | 型別 | 說明 |
|------|------|------|
| slug | string | 字型集合唯一識別碼 |
| name | string | 字型集合名稱 |
| description | string | 字型集合描述 |
| font_families | array | 集合中的字型家族列表 |
| categories | array | 字型分類標籤列表 |

### font_families 項目結構

```json
{
  "name": "Open Sans",
  "fontFamily": "'Open Sans', sans-serif",
  "slug": "open-sans",
  "category": "sans-serif"
}
```

### categories 項目結構

```json
{
  "slug": "sans-serif",
  "name": "Sans Serif"
}
```

### List 回應 Header

| Header | 說明 |
|--------|------|
| X-WP-Total | 已註冊字型集合的總數 |
| X-WP-TotalPages | 總頁數 |

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案**尚未覆蓋**的項目：

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | 外部 JSON 資料來源 | font_families 可來自外部 JSON 檔案路徑，載入時可能失敗 | **未測試**（僅測試內嵌定義） |
| G-02 | 記憶體內分頁 | 使用 `array_slice()` 而非 SQL LIMIT/OFFSET | **未測試**分頁的底層機制 |
| G-03 | font_families 內的 fontFace 定義 | 每個 font_family 可包含 `fontFace` 陣列定義各 font-face 變體 | **未測試** fontFace 子結構 |
| G-04 | 回應 Headers | `X-WP-Total`、`X-WP-TotalPages` | 已測試 total / total_pages |
| G-05 | context 參數 | 僅支援 `view` context | 已測試 view context |
| G-06 | edit / embed context | 是否支援 edit / embed context | **未測試** |
| G-07 | Author 無法存取 | WP Core 中 Author 不具備 `edit_theme_options` | 已測試 Author 被拒絕 |
