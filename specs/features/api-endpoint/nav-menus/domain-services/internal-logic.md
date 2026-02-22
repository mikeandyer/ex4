> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 導覽選單 (Nav Menus) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-menus-controller.php`（繼承自 `WP_REST_Terms_Controller`）
>
> 此控制器管理 `nav_menu` taxonomy 的 CRUD 操作。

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

| 操作                  | Subscriber | Contributor | Author | Editor | Admin |
|----------------------|:----------:|:-----------:|:------:|:------:|:-----:|
| 建立導覽選單          | --         | --          | --     | --     | OK    |
| 讀取導覽選單          | --         | --          | --     | --     | OK    |
| 更新導覽選單          | --         | --          | --     | --     | OK    |
| 刪除導覽選單          | --         | --          | --     | --     | OK    |
| 列表導覽選單          | --         | --          | --     | --     | OK    |

### WordPress Capability 對照

| Capability             | 觸發時機                                     |
|------------------------|---------------------------------------------|
| `edit_theme_options`   | 所有 CRUD 操作皆需此能力（僅 Administrator 擁有） |

---

## 2. 各操作內部邏輯

### 2.1 建立 (CREATE)

**端點**：`POST /wp/v2/menus`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位        | 規則                                                                 |
|------------|----------------------------------------------------------------------|
| name       | 必填，不得為空字串，否則回傳錯誤（`name is required`）                   |
| slug       | 選填；若未提供則由 name 自動生成；碰撞時自動加 `-2` 後綴去重               |
| description| 選填，預設空字串                                                       |
| auto_add   | 選填，布林值，預設 `false`                                              |
| locations  | 選填，字串陣列；每個值需為 `get_registered_nav_menus()` 中已註冊的位置 slug |
| meta       | 選填，自訂中繼資料物件                                                  |

#### 商業邏輯

1. 呼叫 `wp_update_nav_menu_object` 建立選單（WordPress 以 update 函式同時處理建立與更新）。
2. slug 自動生成：由 name 衍生，碰撞時透過 WordPress 內部機制加數字後綴去重。
3. auto_add 設定：若為 true，新建立的頁面會自動加入此選單。
4. locations 處理：
   - 先將此選單從所有先前指派的位置解除關聯。
   - 再透過 `set_theme_mod('nav_menu_locations', ...)` 指派新的位置。
5. description 預設為空字串。

#### 副作用

| 階段 | Hook / 事件                           | 說明                        |
|------|--------------------------------------|-----------------------------|
| 後   | `rest_after_insert_nav_menu` action  | 選單建立完成後觸發            |

- 回傳 HTTP **201 Created**，含 `Location` header。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/menus/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 選單不存在回傳 404（`nav menu not found`）。

#### Context 控制

| 欄位        | view | edit | embed |
|------------|:----:|:----:|:-----:|
| id         | OK   | OK   | OK    |
| name       | OK   | OK   | OK    |
| slug       | OK   | OK   | OK    |
| description| OK   | OK   | --    |
| meta       | OK   | OK   | --    |
| locations  | OK   | OK   | --    |
| auto_add   | OK   | OK   | --    |

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/menus/{id}` 或 `PUT /wp/v2/menus/{id}` 或 `PATCH /wp/v2/menus/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 選單不存在回傳 404（`nav menu not found`）。

#### 輸入驗證

- 與 CREATE 相同的欄位驗證規則。
- 所有欄位皆為選填（部分更新）。

#### 商業邏輯

- **部分更新 (Partial Update)**：僅更新請求中提供的欄位，未提供的欄位保持不變。
- 呼叫 `wp_update_nav_menu_object` 更新選單。
- locations 更新：先從所有位置解除此選單的關聯，再指派新的位置列表。

#### 副作用

- 與 CREATE 相同的 hook 序列。

---

### 2.4 刪除 (DELETE)

**端點**：`DELETE /wp/v2/menus/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 選單不存在回傳 404（`nav menu not found`）。

#### 商業邏輯

- **必須帶 `force=true`**：nav_menu taxonomy 不支援回收桶機制。
  - 未帶 force 或 `force=false` 回傳錯誤（`menus do not support trashing`）。
- 呼叫 `wp_delete_nav_menu` 執行永久刪除。
- 刪除後果：
  - 選單本體從資料庫中移除。
  - 所屬的選單項目（nav_menu_item）失去選單歸屬關聯（不會被刪除，但不再關聯到任何選單）。
  - 選單與位置的指派關係自動清除。
- 回傳格式：`{ "deleted": true, "previous": { ...選單物件 } }`

#### 副作用

| 階段 | Hook / 事件                    | 說明                         |
|------|-------------------------------|------------------------------|
| 後   | `wp_delete_nav_menu` action   | WordPress Core 內部觸發       |

---

### 2.5 列表 (LIST)

**端點**：`GET /wp/v2/menus`

#### 預設行為

- 回傳所有導覽選單。
- 預設每頁 10 筆。

#### 查詢參數

| 參數      | 型別             | 預設值   | 說明                               |
|----------|-----------------|---------|-----------------------------------|
| page     | integer         | 1       | 頁碼（1-based）                    |
| per_page | integer         | 10      | 每頁筆數，最大 100                  |
| search   | string          | --      | 依名稱搜尋                          |
| orderby  | string          | `name`  | `id` / `name` / `slug` / `include` |
| order    | string          | `asc`   | `asc` / `desc`                     |
| include  | array[integer]  | --      | 僅包含指定 ID                       |
| exclude  | array[integer]  | --      | 排除指定 ID                         |
| slug     | array[string]   | --      | 篩選指定 slug                       |

#### 回應 Headers

| Header           | 說明                |
|-----------------|---------------------|
| X-WP-Total      | 符合條件的總筆數      |
| X-WP-TotalPages | 總頁數               |

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位        | 型別           | view | edit | embed | 說明                                    |
|------------|---------------|:----:|:----:|:-----:|-----------------------------------------|
| id         | integer       | OK   | OK   | OK    | 選單 ID（term_id）                       |
| name       | string        | OK   | OK   | OK    | 選單名稱                                 |
| slug       | string        | OK   | OK   | OK    | URL-friendly 名稱                        |
| description| string        | OK   | OK   | --    | 選單描述                                 |
| meta       | object        | OK   | OK   | --    | 自訂中繼資料                              |
| locations  | array[string] | OK   | OK   | --    | 已指派的位置 slug 陣列                     |
| auto_add   | boolean       | OK   | OK   | --    | 是否自動加入新頁面                         |

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案 **尚未覆蓋** 的項目：

| 編號 | 差異項目                             | WordPress Core 行為                                              | 目前規格狀態 |
|------|--------------------------------------|----------------------------------------------------------------|------------|
| G-01 | locations 驗證                        | 指定的 location slug 必須在 `get_registered_nav_menus()` 中已註冊  | 未驗證無效的 location slug |
| G-02 | locations 覆蓋行為                    | 更新 locations 時先解除所有舊指派再指派新的                         | 未測試解除行為 |
| G-03 | orderby 完整枚舉                      | 支援 `id` / `name` / `slug` / `include` / `count` / `description` | 僅測試 `name` 和 `id` |
| G-04 | offset 查詢參數                       | LIST 操作支援 `offset` 跳過前 N 筆                                | 未測試 |
| G-05 | hide_empty 參數                       | 作為 Terms Controller 繼承而來的參數                               | 未測試 |
| G-06 | 回應 Headers                          | `X-WP-Total`, `X-WP-TotalPages`                                 | LIST 有驗證 total/total_pages 值，但未驗證 HTTP headers |
| G-07 | 刪除後選單項目的狀態                    | 刪除選單後其下選單項目失去歸屬但仍存在                              | 已測試選單項目失去歸屬，但未驗證項目本身仍可查詢 |
| G-08 | name 重複處理                          | WordPress Core 允許同名選單（不同於 slug 去重）                     | 未測試 |
| G-09 | meta 註冊驗證                          | meta key 必須先透過 `register_meta` 註冊才能使用                   | 未測試未註冊的 meta key |
