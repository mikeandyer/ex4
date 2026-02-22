> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 全域樣式修訂版本 (Global Styles Revisions) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-global-styles-revisions-controller.php`
>
> 此控制器為**唯讀**端點，僅提供 List 與 Get 操作。修訂版本由更新全域樣式時自動建立。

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
| 列出修訂版本 | -- | -- | -- | -- | OK |
| 取得修訂版本 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `edit_theme_options` | 所有修訂版本操作的基礎權限（僅 Administrator 擁有） |

---

## 2. 各操作內部邏輯

### 2.1 列表 (LIST)

**端點**：`GET /wp/v2/global-styles/{parent}/revisions`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 參數 | 型別 | 預設值 | 說明 |
|------|------|--------|------|
| parent | integer | -- | 必填。父全域樣式的 post ID，必須存在，否則回傳 404。 |
| page | integer | 1 | 頁碼（1-based） |
| per_page | integer | 10 | 每頁筆數 |
| offset | integer | -- | 跳過前 N 筆 |

#### 商業邏輯

1. 驗證父全域樣式（parent）存在且為有效的 `wp_global_styles` post。
2. 驗證父全域樣式包含有效的 JSON 內容，且具備 `isGlobalStylesUserThemeJSON` 旗標。
3. 檢查 `wp_revisions_enabled` 是否啟用修訂版本功能。
4. 查詢修訂版本：
   - 排序：依 `date` 及 `ID` 降序排列（`DESC`）。
   - 預設每頁 10 筆。
5. 逐一從修訂版本的 `post_content` 解析 JSON，提取 `styles` 與 `settings`。
6. 若無修訂版本，回傳空陣列。

#### 副作用

- 設定回應 header：`X-WP-Total`（總筆數）、`X-WP-TotalPages`（總頁數）。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/global-styles/{parent}/revisions/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須具備 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| parent | 必填。父全域樣式必須存在，否則回傳 404（`global styles not found`）。 |
| id | 必填。修訂版本必須存在，否則回傳 404（`revision not found`）。 |
| context | 選填。`view`（預設）/ `edit` / `embed`。 |

#### 商業邏輯

1. 驗證父全域樣式存在。
2. 透過 revision ID 取得修訂版本 post 物件。
3. 驗證修訂版本的 `post_parent` 對應到正確的父全域樣式。
4. 從修訂版本的 `post_content` 解析 JSON，提取 `styles` 與 `settings` 快照。
5. 根據 `context` 參數過濾回傳欄位。

#### 副作用

- 無。

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位 | 型別 | view | edit | embed | 說明 |
|------|------|:----:|:----:|:-----:|------|
| id | integer | OK | OK | OK | 修訂版本 ID |
| parent | integer | OK | OK | OK | 父全域樣式 post ID |
| author | integer | OK | OK | OK | 建立修訂版本的用戶 ID |
| date | string (ISO) | OK | OK | OK | 本地時間 |
| date_gmt | string (ISO) | OK | OK | -- | GMT 時間 |
| modified | string (ISO) | OK | OK | -- | 最後修改本地時間 |
| modified_gmt | string (ISO) | OK | OK | -- | 最後修改 GMT 時間 |
| settings | object | OK | OK | -- | 該修訂版本的設定快照 |
| styles | object | OK | OK | -- | 該修訂版本的樣式快照 |

### 從父 Schema 移除的欄位

以下欄位存在於標準 post revision 中，但已從全域樣式修訂版本 schema 中移除：

- `guid`
- `slug`
- `meta`
- `content`
- `title`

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
| G-01 | isGlobalStylesUserThemeJSON 旗標驗證 | 列表時驗證父全域樣式含有效 JSON 及此旗標 | **未測試** |
| G-02 | wp_revisions_enabled 檢查 | 列表時檢查修訂版本功能是否啟用 | **未測試** |
| G-03 | date_gmt / modified / modified_gmt | 回應中含 GMT 版本及 modified 時間欄位 | **未測試**（僅驗證 date 欄位存在） |
| G-04 | offset 參數 | 支援 offset 跳過前 N 筆修訂版本 | **未測試** |
| G-05 | embed context 精簡欄位 | embed context 僅回傳 id、author、date | 已測試 embed context 基本欄位 |
| G-06 | 移除的 Schema 欄位 | 修訂版本不含 guid、slug、meta、content、title | **未測試**（未驗證欄位不存在） |
| G-07 | 修訂版本的 post_parent 驗證 | 取得修訂版本時驗證其 post_parent 匹配 parent 參數 | 已測試（parent 指向父全域樣式） |
| G-08 | 回應 Headers | `X-WP-Total`、`X-WP-TotalPages` | 已測試 total / total_pages 值 |
