> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 小工具 (Widgets) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-widgets-controller.php`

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

Widgets 端點僅限 Administrator 存取，所有操作均需 `edit_theme_options` capability。

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 建立小工具 | -- | -- | -- | -- | OK |
| 讀取小工具 | -- | -- | -- | -- | OK |
| 更新小工具 | -- | -- | -- | -- | OK |
| 刪除小工具 | -- | -- | -- | -- | OK |
| 列表小工具 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `edit_theme_options` | 所有小工具操作的基礎權限 |

---

## 2. 各操作內部邏輯

### 2.1 建立 (CREATE)

**端點**：`POST /wp/v2/widgets`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id_base | 必填。必須為已註冊的 widget type ID |
| sidebar | 必填。必須為已註冊的 sidebar ID |
| instance | 選填。物件格式，支援 raw 或 encoded（base64 + hash）格式 |
| form_data | 選填。URL-encoded 字串，用於傳統表單提交方式 |

#### 商業邏輯

1. 根據 `id_base` 確定小工具類型。
2. **自動產生 ID**：系統自動為小工具分配數字編號。格式為 `{id_base}-{number}`（例如 `text-2`, `text-3`...）。數字從已存在的同類型小工具最大編號 +1 開始。
3. Instance 處理：
   - **Raw 格式**：直接設定 instance（需 widget type 啟用 `show_instance_in_rest`）。
   - **Encoded 格式**：base64 編碼 + hash，透過 `hash_equals` 驗證完整性。
   - **Form data 格式**：URL-encoded 字串，模擬傳統表單提交，呼叫 widget 的 `update()` 方法。
4. 將小工具加入指定的 sidebar。
5. 透過 `wp_set_sidebars_widgets()` 更新 sidebar-widget 對應關係。

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 後 | `rest_after_save_widget` action | 小工具儲存完成後觸發 |

- 回傳 HTTP **201 Created**。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/widgets/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。小工具必須存在，否則回傳 404 |
| context | 選填。`view`（預設）/ `edit` / `embed` |

#### 商業邏輯

- 透過全域 `$wp_registered_widgets` 查找小工具。
- 根據 `context` 參數決定回傳欄位範圍（見第 3 節）。
- `edit` context 額外回傳 `instance`（含 raw 和 encoded）與 `rendered_form`（HTML 表單）。

#### 副作用

- 無。

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/widgets/{id}` 或 `PUT /wp/v2/widgets/{id}` 或 `PATCH /wp/v2/widgets/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。小工具必須存在，否則回傳 404 |
| sidebar | 選填。若提供，必須為已註冊的 sidebar ID |
| instance | 選填。與 CREATE 相同的格式規則 |
| form_data | 選填。URL-encoded 字串 |

#### 商業邏輯

1. 支援 **instance 修改**：透過 instance 或 form_data 更新小工具設定。
2. 支援 **sidebar 重新指派**：可將小工具移至不同的 sidebar（包含 `wp_inactive_widgets`）。
3. 可同時執行 instance 修改與 sidebar 重新指派。
4. 透過 `wp_set_sidebars_widgets()` 更新 sidebar-widget 對應關係。

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 後 | `rest_after_save_widget` action | 小工具儲存完成後觸發 |

---

### 2.4 刪除 (DELETE)

**端點**：`DELETE /wp/v2/widgets/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。小工具必須存在，否則回傳 404 |
| force | 選填。布林值，預設 `false` |

#### 商業邏輯

##### force=false（預設行為：移至停用區）

- 將小工具從目前 sidebar 移至 `wp_inactive_widgets`。
- 小工具實例（instance）保留不刪除。
- 回傳小工具物件，`sidebar` 為 `wp_inactive_widgets`。

##### force=true（永久刪除）

- 從所有 sidebar 中移除小工具。
- 刪除小工具的 instance 資料。
- 回傳格式：`{ "deleted": true, "previous": { ... } }`

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 後 | `rest_after_delete_widget` action | 小工具刪除後觸發 |

---

### 2.5 列表 (LIST)

**端點**：`GET /wp/v2/widgets`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 參數 | 規則 |
|------|------|
| sidebar | 選填。篩選指定 sidebar 的小工具 |
| context | 選填。`view`（預設）/ `edit` / `embed` |

#### 商業邏輯

1. 遍歷所有已註冊的 sidebar，收集所有小工具。
2. 若提供 `sidebar` 參數，僅回傳該 sidebar 中的小工具。
3. `wp_inactive_widgets` 被視為一般 sidebar，可作為篩選目標。
4. 無分頁機制（一次回傳所有符合條件的小工具）。

#### 副作用

- 無。

---

## 3. 回應格式

### 各 Context 包含欄位

| 欄位 | view | edit | embed | 說明 |
|------|:----:|:----:|:-----:|------|
| id | OK | OK | OK | 小工具唯一識別碼（如 `text-2`） |
| id_base | OK | OK | OK | 小工具類型（如 `text`） |
| sidebar | OK | OK | OK | 所屬 sidebar ID |
| rendered | OK | OK | -- | 小工具渲染後的 HTML |
| rendered_form | -- | OK | -- | 小工具設定表單 HTML |
| instance | -- | OK | -- | 小工具 instance（含 raw 和 encoded） |

### Instance 物件結構

```json
{
  "encoded": "base64-encoded-string",
  "hash": "hash-for-verification",
  "raw": {
    "title": "My Widget",
    "text": "Widget content"
  }
}
```

### 刪除操作回應

- **停用**（`force=false`）：回傳小工具物件，`sidebar` 為 `wp_inactive_widgets`。
- **永久刪除**（`force=true`）：回傳 `{ "deleted": true, "previous": { ... } }`。

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | Instance encoded 格式 | 支援 base64 + hash_equals 驗證的 encoded instance | 未測試（僅測試 raw instance） |
| G-02 | Form data 更新方式 | 支援 URL-encoded form_data 字串進行小工具更新 | 未測試 |
| G-03 | hash_equals 驗證 | Encoded instance 需通過 hash 完整性驗證 | 未測試 |
| G-04 | rendered_form 欄位 | edit context 回傳小工具設定表單 HTML | 未測試 |
| G-05 | show_instance_in_rest | raw instance 需要 widget type 啟用此選項 | 未測試 |
| G-06 | `rest_after_save_widget` action | 建立/更新後觸發的 action hook | 未驗證事件觸發 |
| G-07 | `rest_after_delete_widget` action | 刪除後觸發的 action hook | 未驗證事件觸發 |
| G-08 | 無效的 id_base | 提供未註冊的 widget type ID 時的錯誤處理 | 未測試 |
| G-09 | 無效的 sidebar | 提供未註冊的 sidebar ID 時的錯誤處理 | 未測試 |
| G-10 | 永久刪除回應格式 | force=true 時回傳 `{deleted: true, previous: {...}}` | 已部分覆蓋（有驗證 deleted 欄位） |

### Feature 已涵蓋且與內部邏輯一致

- 僅 Administrator 可執行所有小工具操作
- 自動產生唯一 ID（`{id_base}-{number}` 格式，遞增編號）
- id_base 和 sidebar 為必填
- 不存在的小工具回傳 404
- 預設刪除移至 `wp_inactive_widgets`
- force=true 永久刪除
- 支援 sidebar 重新指派（含移至停用區）
- 支援同時移動並更新 instance
- context 欄位控制（view/edit/embed）
- 依 sidebar 篩選列表
