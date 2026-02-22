> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 外掛管理 (Plugins) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-plugins-controller.php`

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [安裝 (CREATE)](#21-安裝-create)
   - 2.2 [讀取 (GET)](#22-讀取-get)
   - 2.3 [更新 (UPDATE)](#23-更新-update)
   - 2.4 [刪除 (DELETE)](#24-刪除-delete)
   - 2.5 [列表 (LIST)](#25-列表-list)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

Plugins 端點僅限 Administrator 存取。不同操作需要不同的 capability 組合。

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 安裝外掛 | -- | -- | -- | -- | OK |
| 讀取外掛 | -- | -- | -- | -- | OK |
| 啟用/停用外掛 | -- | -- | -- | -- | OK |
| 刪除外掛 | -- | -- | -- | -- | OK |
| 列表外掛 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `install_plugins` | 從 WordPress.org 安裝新外掛 |
| `activate_plugins` | 列表外掛、啟用/停用外掛、刪除外掛 |
| `activate_plugin` | 啟用特定外掛（per-plugin 能力檢查） |
| `deactivate_plugin` | 停用特定外掛（per-plugin 能力檢查） |
| `delete_plugins` | 刪除外掛檔案（需搭配 `activate_plugins`） |

---

## 2. 各操作內部邏輯

### 2.1 安裝 (CREATE)

**端點**：`POST /wp/v2/plugins`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `install_plugins` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| slug | 必填。WordPress.org 上的外掛 slug |
| status | 選填。`inactive`（預設）或 `active`。其他值回傳錯誤 |

#### 商業邏輯

1. 檢查外掛是否已安裝（透過 slug 比對已存在外掛），若已存在回傳錯誤（`plugin already installed`）。
2. 從 WordPress.org Plugin API 查詢外掛資訊，若找不到回傳錯誤（`plugin not found on wordpress.org`）。
3. 透過 `Plugin_Upgrader` 類別下載並安裝外掛。
4. 安裝後預設狀態為 `inactive`。
5. 若指定 `status=active`，安裝完成後自動呼叫 `activate_plugin()` 啟用。

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 安裝 | WordPress Plugin Upgrader | 下載、解壓、安裝外掛檔案到 `wp-content/plugins/` |
| 啟用 | `activate_plugin` action | 若指定 status=active，觸發外掛啟用 |
| 啟用 | `activated_plugin` action | 外掛啟用完成 |

- 回傳 HTTP **201 Created**。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/plugins/{plugin}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `activate_plugins` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| plugin | 必填。外掛識別碼（如 `akismet/akismet`），不存在回傳 404 |
| context | 選填。`view`（預設）/ `edit` / `embed` |

#### 商業邏輯

- 透過 `get_plugins()` 取得已安裝外掛列表，查找指定外掛。
- 外掛識別碼格式為 `{directory}/{file}`（如 `akismet/akismet`）。
- 根據 `context` 參數決定回傳欄位範圍。

#### 副作用

- 無。

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/plugins/{plugin}` 或 `PUT /wp/v2/plugins/{plugin}` 或 `PATCH /wp/v2/plugins/{plugin}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 啟用操作需 `activate_plugin` capability（per-plugin 檢查）。
3. 停用操作需 `deactivate_plugin` capability（per-plugin 檢查）。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| plugin | 必填。外掛必須存在，不存在回傳 404 |
| status | 必填。`active` / `inactive` / `network-active`（多站台）。其他值回傳錯誤 |

#### 商業邏輯

1. 更新操作主要用於**啟用/停用外掛**。
2. 狀態轉換：
   - `inactive` -> `active`：呼叫 `activate_plugin()`。
   - `active` -> `inactive`：呼叫 `deactivate_plugins()`。
   - 同狀態重複設定（如已 active 再設 active）：操作成功，無副作用。
3. **唯讀欄位被忽略**：name、version、description 等欄位不可透過更新修改，請求中包含這些欄位會被靜默忽略。

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 啟用 | `activate_plugin` / `activated_plugin` action | 外掛啟用時觸發 |
| 停用 | `deactivate_plugin` / `deactivated_plugin` action | 外掛停用時觸發 |

---

### 2.4 刪除 (DELETE)

**端點**：`DELETE /wp/v2/plugins/{plugin}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須同時擁有 `activate_plugins` 與 `delete_plugins` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| plugin | 必填。外掛必須存在，不存在回傳 404 |

#### 商業邏輯

1. **必須先停用**：外掛必須為 `inactive` 狀態才能刪除。若為 `active`，回傳錯誤（`plugin must be deactivated before deleting`）。
2. 呼叫 `delete_plugins()` 永久刪除外掛檔案。
3. 刪除操作會移除外掛目錄下的所有檔案。
4. 回傳格式含 `deleted: true` 與外掛資訊。

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 刪除前 | `delete_plugin` action | 外掛檔案刪除前觸發 |
| 刪除後 | `deleted_plugin` action | 外掛檔案刪除後觸發 |

---

### 2.5 列表 (LIST)

**端點**：`GET /wp/v2/plugins`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `activate_plugins` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 參數 | 規則 |
|------|------|
| status | 選填。篩選 `active` / `inactive` / `network-active` |
| search | 選填。依關鍵字搜尋外掛名稱 |
| context | 選填。`view`（預設）/ `edit` / `embed` |

#### 商業邏輯

1. 透過 `get_plugins()` 取得所有已安裝外掛。
2. 支援依 `status` 篩選（active/inactive）。
3. 支援依 `search` 關鍵字搜尋。
4. **無分頁機制**：一次回傳所有符合條件的外掛。

#### 副作用

- 無。

---

## 3. 回應格式

### 各 Context 包含欄位

| 欄位 | 型別 | view | edit | embed | 唯讀 | 說明 |
|------|------|:----:|:----:|:-----:|:----:|------|
| plugin | string | OK | OK | OK | OK | 外掛識別碼（如 `akismet/akismet`） |
| status | string | OK | OK | OK | -- | 狀態：`active` / `inactive` / `network-active` |
| name | string | OK | OK | OK | OK | 外掛名稱 |
| version | string | OK | OK | -- | OK | 版本號 |
| description | object | OK | OK | -- | OK | view: `{rendered}`; edit: `{rendered, raw}` |
| author | string | OK | OK | -- | OK | 作者名稱 |
| author_uri | string (URL) | OK | OK | -- | OK | 作者網站 |
| plugin_uri | string (URL) | OK | OK | -- | OK | 外掛網站 |
| requires_wp | string | OK | OK | -- | OK | 最低 WordPress 版本需求 |
| requires_php | string | OK | OK | -- | OK | 最低 PHP 版本需求 |
| network_only | boolean | OK | OK | -- | OK | 是否僅限多站台網路啟用 |
| textdomain | string | OK | OK | -- | OK | 文字域（i18n） |

### 刪除操作回應

```json
{
  "deleted": true,
  "previous": {
    "plugin": "akismet/akismet",
    "status": "inactive",
    "name": "Akismet",
    "version": "5.3",
    ...
  }
}
```

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | `network-active` 狀態 | 多站台環境下的網路啟用狀態 | 未測試 |
| G-02 | Plugin_Upgrader 下載過程 | 從 WordPress.org 下載、解壓、安裝外掛的完整流程 | 未測試（使用 fake adapter） |
| G-03 | per-plugin capability | `activate_plugin` / `deactivate_plugin` 是針對特定外掛的能力檢查 | 未測試（僅測試角色層級） |
| G-04 | 外掛啟用時的錯誤處理 | 外掛啟用時若產生 fatal error，WordPress 會自動停用並回傳錯誤 | 未測試 |
| G-05 | 刪除回應格式 | 回傳 `{deleted: true, previous: {...}}` | 已部分覆蓋（有驗證 deleted 欄位） |
| G-06 | description 物件結構 | view context 含 `rendered`；edit context 含 `rendered` + `raw` | 已部分覆蓋（有測試 edit context 含 raw） |
| G-07 | `delete_plugin` / `deleted_plugin` action | 刪除前後觸發的 hook | 未驗證事件觸發 |
| G-08 | `activate_plugin` / `activated_plugin` action | 啟用前後觸發的 hook | 未驗證事件觸發 |
| G-09 | 檔案系統權限 | 安裝/刪除需要檔案系統寫入權限 | 未測試 |
| G-10 | author_uri / plugin_uri | 外掛作者網站與外掛網站 URL | 未測試具體值 |

### Feature 已涵蓋且與內部邏輯一致

- 僅 Administrator 可執行所有外掛操作
- slug 必填（安裝）
- 外掛已安裝時不可重複安裝
- WordPress.org 不存在的 slug 回傳錯誤
- 安裝後預設為 inactive
- 安裝並同時啟用（status=active）
- 無效 status 值被拒絕
- 啟用/停用外掛（status 切換）
- 同狀態重複設定仍成功
- 唯讀欄位不可修改
- 必須先停用才能刪除
- 不存在的外掛回傳 404
- 依 status 篩選列表
- 依關鍵字搜尋列表
- context 欄位控制（view/edit/embed）
- 刪除後再查詢回傳 404
- 刪除不影響其他外掛
- 先停用再刪除的完整流程
