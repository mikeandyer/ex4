> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 選單項目修訂版本 (Nav Menu Item Revisions) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-menu-items-controller.php`（修訂版本端點）
>
> 此控制器管理 `nav_menu_item` post type 的修訂版本與自動儲存操作。

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [建立自動儲存 (CREATE AUTOSAVE)](#21-建立自動儲存-create-autosave)
   - 2.2 [列表修訂版本 (LIST)](#22-列表修訂版本-list)
   - 2.3 [取得修訂版本 (GET)](#23-取得修訂版本-get)
   - 2.4 [刪除修訂版本 (DELETE)](#24-刪除修訂版本-delete)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

### 各角色 x 操作能力對照表

| 操作                   | Subscriber | Contributor | Author | Editor | Admin |
|-----------------------|:----------:|:-----------:|:------:|:------:|:-----:|
| 建立自動儲存            | --         | --          | --     | --     | OK    |
| 列表修訂版本            | --         | --          | --     | --     | OK    |
| 取得修訂版本            | --         | --          | --     | --     | OK    |
| 刪除修訂版本            | --         | --          | --     | --     | OK    |

### WordPress Capability 對照

| Capability             | 觸發時機                                     |
|------------------------|---------------------------------------------|
| `edit_theme_options`   | 所有操作皆需此能力（僅 Administrator 擁有）      |

---

## 2. 各操作內部邏輯

### 2.1 建立自動儲存 (CREATE AUTOSAVE)

**端點**：`POST /wp/v2/menu-items/{parent_id}/autosaves`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 父選單項目必須存在，否則回傳 404（`menu item not found`）。

#### 輸入驗證

| 欄位    | 規則                                                    |
|--------|--------------------------------------------------------|
| title  | 選填，修改後的標題                                        |
| url    | 選填，修改後的 URL                                        |
| 其他欄位 | 與選單項目更新時的欄位規則相同                               |

#### 商業邏輯

1. 建立自動儲存版本：儲存選單項目的暫存變更。
2. **覆蓋行為**：同一用戶對同一選單項目的新自動儲存會覆蓋先前的自動儲存。
3. **隔離性**：自動儲存 **不影響** 父選單項目的已發布內容。
4. 回傳的修訂版本物件中，`parent` 欄位指向原始選單項目 ID。

#### 副作用

- 建立或覆蓋 `autosave` 類型的修訂版本記錄。

---

### 2.2 列表修訂版本 (LIST)

**端點**：`GET /wp/v2/menu-items/{parent_id}/revisions`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 父選單項目必須存在，否則回傳 404（`menu item not found`）。

#### 預設行為

- 依日期 **降序** 排列（最新的在前）。
- 預設每頁 10 筆。

#### 查詢參數

| 參數       | 型別    | 預設值  | 說明                    |
|-----------|--------|--------|------------------------|
| page      | integer| 1      | 頁碼（1-based）          |
| per_page  | integer| 10     | 每頁筆數，最大 100        |

#### 回應 Headers

| Header           | 說明                |
|-----------------|---------------------|
| X-WP-Total      | 修訂版本總筆數        |
| X-WP-TotalPages | 總頁數               |

---

### 2.3 取得修訂版本 (GET)

**端點**：`GET /wp/v2/menu-items/{parent_id}/revisions/{revision_id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 父選單項目必須存在，否則回傳 404（`menu item not found`）。
4. 修訂版本必須存在，否則回傳 404（`revision not found`）。
5. 修訂版本的 `parent` 必須與指定的父選單項目匹配，否則回傳 404（`revision not found`）。

#### 商業邏輯

- 驗證三重所有權：父選單項目存在 + 修訂版本存在 + 修訂版本歸屬正確。
- 依據 context 參數回傳對應欄位範圍。

---

### 2.4 刪除修訂版本 (DELETE)

**端點**：`DELETE /wp/v2/menu-items/{parent_id}/revisions/{revision_id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 父選單項目必須存在，否則回傳 404（`menu item not found`）。
4. 修訂版本必須存在，否則回傳 404（`revision not found`）。
5. 修訂版本的 `parent` 必須與指定的父選單項目匹配，否則回傳 404（`revision not found`）。

#### 商業邏輯

- **必須帶 `force=true`**：修訂版本不支援回收桶機制。
  - 未帶 force 或 `force=false` 回傳錯誤（`revisions do not support trashing`）。
- 永久從資料庫中移除修訂版本。
- **隔離性**：刪除修訂版本 **不影響** 父選單項目。

---

## 3. 回應格式

### 修訂版本欄位

| 欄位          | 型別          | 說明                                  |
|--------------|--------------|--------------------------------------|
| id           | integer      | 修訂版本 ID                            |
| author       | integer      | 建立修訂版本的用戶 ID                   |
| date         | string (ISO) | 本地時間                               |
| date_gmt     | string (ISO) | GMT 時間                               |
| modified     | string (ISO) | 最後修改本地時間                        |
| modified_gmt | string (ISO) | 最後修改 GMT 時間                       |
| parent       | integer      | 父選單項目 ID                           |
| slug         | string       | 修訂版本 slug                           |
| guid         | object       | 全域唯一識別碼                          |
| title        | object       | 修訂版本標題（`{rendered}`/`{rendered, raw}`） |

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案 **尚未覆蓋** 的項目：

| 編號 | 差異項目                           | WordPress Core 行為                                            | 目前規格狀態 |
|------|-------------------------------------|---------------------------------------------------------------|------------|
| G-01 | 不同用戶的自動儲存                    | 不同用戶對同一選單項目各自維護獨立的自動儲存                       | 未測試（僅測試同一用戶覆蓋行為） |
| G-02 | 自動儲存的欄位完整性                  | 自動儲存可包含 url、status、menu_order 等所有欄位                 | 僅測試 title 和 url |
| G-03 | 回應 Headers                         | `X-WP-Total`, `X-WP-TotalPages`                               | LIST 有驗證 total/total_pages 值，但未驗證 HTTP headers |
| G-04 | Context 控制                         | 支援 view/edit/embed context 控制回傳欄位                       | 未測試 context 參數 |
| G-05 | 排序參數                              | LIST 支援 orderby（date/id）和 order（asc/desc）                | 未測試不同排序方式 |
| G-06 | 刪除回傳格式                          | 刪除回傳修訂版本完整物件                                         | 已驗證 id 和 parent |
