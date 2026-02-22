> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 選單項目 (Nav Menu Items) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-menu-items-controller.php`（繼承自 `WP_REST_Posts_Controller`）
>
> 此控制器管理 `nav_menu_item` post type 的 CRUD 操作。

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

| 操作                 | Subscriber | Contributor | Author | Editor | Admin |
|---------------------|:----------:|:-----------:|:------:|:------:|:-----:|
| 建立選單項目          | --         | --          | --     | --     | OK    |
| 讀取選單項目          | --         | --          | --     | --     | OK    |
| 更新選單項目          | --         | --          | --     | --     | OK    |
| 刪除選單項目          | --         | --          | --     | --     | OK    |
| 列表選單項目          | --         | --          | --     | --     | OK    |

### WordPress Capability 對照

| Capability             | 觸發時機                                     |
|------------------------|---------------------------------------------|
| `edit_theme_options`   | 所有 CRUD 操作皆需此能力（僅 Administrator 擁有） |

---

## 2. 各操作內部邏輯

### 2.1 建立 (CREATE)

**端點**：`POST /wp/v2/menu-items`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位       | 規則                                                                                     |
|-----------|------------------------------------------------------------------------------------------|
| type      | 必填。有效值：`custom`、`post_type`、`taxonomy`、`post_type_archive`                         |
| menus     | 必填，整數，指定選單項目所屬的導覽選單 ID                                                     |
| title     | `custom` 類型必填（`title is required for custom type`）                                    |
| url       | `custom` 類型必填（`url is required for custom type`）                                      |
| object    | `post_type`、`taxonomy`、`post_type_archive` 類型必填，需為有效的 post type 或 taxonomy 名稱  |
| object_id | `post_type`、`taxonomy` 類型必填，需為已存在的有效物件 ID                                     |
| status    | 選填，僅允許 `draft` 或 `publish`                                                          |
| parent    | 選填，預設 0（頂層項目）                                                                    |
| menu_order| 選填，預設 1（0 會被自動修正為 1）                                                           |
| target    | 選填，連結開啟方式（如 `_blank`）                                                           |
| classes   | 選填，字串陣列，儲存時以空格串接為字串                                                        |
| xfn       | 選填，字串陣列，儲存時以空格串接為字串                                                        |
| attr_title| 選填，連結的 title 屬性                                                                    |
| description| 選填，選單項目描述                                                                         |

#### 類型特定驗證規則

| 類型               | 必要欄位                           | 驗證邏輯                                                    |
|-------------------|-----------------------------------|-------------------------------------------------------------|
| custom            | title + url                       | 兩者皆為必填                                                  |
| post_type         | object + object_id                | object 需為已註冊的 post type；object_id 需為存在的 post       |
| taxonomy          | object + object_id                | object 需為已註冊的 taxonomy；object_id 需為存在的 term        |
| post_type_archive | object                            | object 需為已註冊且支援 archive 的 post type                  |

#### 商業邏輯

1. `post_type` 強制設為 `nav_menu_item`。
2. status 預設為 `publish`。
3. parent 預設為 0（頂層）。
4. menu_order 預設為 1；若傳入 0 會被自動修正為 1。
5. classes 和 xfn 以陣列接收，內部以空格串接的字串形式儲存。
6. 單一選單模型：每個選單項目只屬於一個導覽選單。

#### 副作用

- 回傳 HTTP **201 Created**，含 `Location` header。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/menu-items/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 選單項目不存在回傳 404（`menu item not found`）。

#### Context 控制

| 欄位          | view | edit | embed |
|--------------|:----:|:----:|:-----:|
| id           | OK   | OK   | OK    |
| title        | OK   | OK   | OK    |
| url          | OK   | OK   | OK    |
| type         | OK   | OK   | OK    |
| status       | OK   | OK   | --    |
| attr_title   | OK   | OK   | --    |
| description  | OK   | OK   | --    |
| type_label   | OK   | OK   | --    |
| object       | OK   | OK   | --    |
| object_id    | OK   | OK   | --    |
| parent       | OK   | OK   | --    |
| menu_order   | OK   | OK   | --    |
| target       | OK   | OK   | --    |
| classes      | OK   | OK   | --    |
| xfn          | OK   | OK   | --    |
| invalid      | OK   | OK   | --    |
| meta         | OK   | OK   | --    |
| menus        | OK   | OK   | --    |

- title 在 view/embed context 回傳 `{rendered}`；在 edit context 額外含 `raw`。

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/menu-items/{id}` 或 `PUT /wp/v2/menu-items/{id}` 或 `PATCH /wp/v2/menu-items/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 選單項目不存在回傳 404（`menu item not found`）。

#### 輸入驗證

- 與 CREATE 相同的欄位驗證規則（類型特定驗證仍然適用）。
- 所有欄位皆為選填（部分更新）。

#### 商業邏輯

- **部分更新 (Partial Update)**：僅更新請求中提供的欄位，未提供的欄位保持不變。
- 可更新的欄位包括：title、url、status、parent、menu_order、target、classes、xfn、attr_title、description。

#### 副作用

- 無特殊副作用。

---

### 2.4 刪除 (DELETE)

**端點**：`DELETE /wp/v2/menu-items/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（Administrator），否則回傳 403。
3. 選單項目不存在回傳 404（`menu item not found`）。

#### 商業邏輯

- **必須帶 `force=true`**：nav_menu_item 不支援回收桶機制。
  - 未帶 force 或 `force=false` 回傳錯誤（`menu items do not support trashing`）。
- 永久刪除選單項目。
- 刪除後果：
  - 子選單項目的 `parent` 重設為 0（提升為頂層項目）。
- 回傳格式：`{ "deleted": true, "previous": { ...選單項目物件 } }`

---

### 2.5 列表 (LIST)

**端點**：`GET /wp/v2/menu-items`

#### 預設行為

- 預設依 `menu_order` 升序排列。
- 預設每頁 **100** 筆（不同於一般 post type 的 10 筆）。

#### 查詢參數

| 參數       | 型別            | 預設值        | 說明                                    |
|-----------|----------------|--------------|----------------------------------------|
| page      | integer        | 1            | 頁碼（1-based）                          |
| per_page  | integer        | 100          | 每頁筆數，最大 100                        |
| menus     | integer        | --           | 篩選指定導覽選單的項目                     |
| status    | string / array | `publish`    | 篩選狀態（`publish` / `draft`）           |
| orderby   | string         | `menu_order` | `menu_order` / `id` / `date` / `title`  |
| order     | string         | `asc`        | `asc` / `desc`                          |
| search    | string         | --           | 搜尋關鍵字                               |

#### 回應 Headers

| Header           | 說明                |
|-----------------|---------------------|
| X-WP-Total      | 符合條件的總筆數      |
| X-WP-TotalPages | 總頁數               |

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位          | 型別           | view | edit | embed | 說明                                          |
|--------------|---------------|:----:|:----:|:-----:|----------------------------------------------|
| id           | integer       | OK   | OK   | OK    | 選單項目 ID                                    |
| title        | object        | OK   | OK   | OK    | view/embed: `{rendered}`; edit: `{rendered, raw}` |
| url          | string        | OK   | OK   | OK    | 連結 URL                                       |
| status       | string        | OK   | OK   | --    | `publish` / `draft`                            |
| attr_title   | string        | OK   | OK   | --    | HTML title 屬性                                |
| description  | string        | OK   | OK   | --    | 項目描述                                        |
| type         | string        | OK   | OK   | OK    | `custom` / `post_type` / `taxonomy` / `post_type_archive` |
| type_label   | string        | OK   | OK   | --    | 類型的可讀標籤（唯讀）                            |
| object       | string        | OK   | OK   | --    | 關聯物件類型（如 `post`、`page`、`category`）     |
| object_id    | integer       | OK   | OK   | --    | 關聯物件 ID                                     |
| parent       | integer       | OK   | OK   | --    | 父選單項目 ID（0 表示頂層）                       |
| menu_order   | integer       | OK   | OK   | --    | 排序順序                                        |
| target       | string        | OK   | OK   | --    | 連結開啟方式（如 `_blank`）                       |
| classes      | array[string] | OK   | OK   | --    | CSS class 陣列                                  |
| xfn          | array[string] | OK   | OK   | --    | XFN 關係陣列                                    |
| invalid      | boolean       | OK   | OK   | --    | 是否為無效連結（唯讀）                             |
| meta         | object        | OK   | OK   | --    | 自訂中繼資料                                     |
| menus        | integer       | OK   | OK   | --    | 所屬導覽選單 ID                                  |

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案 **尚未覆蓋** 的項目：

| 編號 | 差異項目                                | WordPress Core 行為                                                  | 目前規格狀態 |
|------|-----------------------------------------|---------------------------------------------------------------------|------------|
| G-01 | post_type_archive 類型                   | 支援 `post_type_archive` 類型的選單項目建立                            | 未測試      |
| G-02 | object 驗證（post_type 類型）            | object 必須為已註冊的 post type，否則回傳驗證錯誤                       | 未測試無效 object 值 |
| G-03 | object 驗證（taxonomy 類型）             | object 必須為已註冊的 taxonomy，否則回傳驗證錯誤                        | 未測試無效 object 值 |
| G-04 | object_id 驗證                           | object_id 指向的物件必須存在，否則回傳驗證錯誤                          | 未測試不存在的 object_id |
| G-05 | menu_order 零值修正                      | `menu_order=0` 自動修正為 1                                          | 未測試      |
| G-06 | classes/xfn 儲存格式                     | 陣列在內部以空格串接字串儲存                                           | 未驗證內部儲存格式 |
| G-07 | invalid 唯讀欄位                         | 系統自動偵測連結是否有效並標記                                          | 未測試      |
| G-08 | type_label 唯讀欄位                      | 系統自動產生的類型可讀標籤                                              | 未驗證回傳值 |
| G-09 | status 限制                              | 僅允許 `draft` 和 `publish`，不支援其他 post status                    | 未測試無效 status 值 |
| G-10 | 刪除後子項目 parent 歸零                  | 刪除父項目時子項目 parent 重設為 0                                     | 已覆蓋      |
| G-11 | 回應 Headers                             | `X-WP-Total`, `X-WP-TotalPages`                                     | LIST 有驗證 total/total_pages 值，但未驗證 HTTP headers |
| G-12 | 預設 per_page                            | 預設每頁 100 筆（不同於一般的 10 筆）                                   | 未明確驗證預設值 |
| G-13 | 單一選單模型                              | 每個選單項目只能歸屬一個選單，移動到新選單會自動從舊選單移除               | 未測試跨選單移動 |
