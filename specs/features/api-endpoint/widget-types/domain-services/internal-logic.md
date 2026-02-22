> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 小工具類型 (Widget Types) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-widget-types-controller.php`

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [列表 (LIST)](#21-列表-list)
   - 2.2 [讀取 (GET)](#22-讀取-get)
   - 2.3 [Encode 端點 (RPC)](#23-encode-端點-rpc)
   - 2.4 [Render 端點](#24-render-端點)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

Widget Types 端點為**唯讀**資源，僅限 Administrator 存取。

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 列表小工具類型 | -- | -- | -- | -- | OK |
| 讀取小工具類型 | -- | -- | -- | -- | OK |
| Encode（表單提交） | -- | -- | -- | -- | OK |
| Render（渲染預覽） | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `edit_theme_options` | 所有小工具類型操作的基礎權限 |

---

## 2. 各操作內部邏輯

### 2.1 列表 (LIST)

**端點**：`GET /wp/v2/widget-types`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 參數 | 規則 |
|------|------|
| context | 選填。`edit`（預設）/ `embed` |

#### 商業邏輯

1. 從全域 `$wp_registered_widgets` 取得所有已註冊的 widget 類型。
2. 依字母順序排序。
3. 無分頁機制，一次回傳所有結果。

#### 副作用

- 無。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/widget-types/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。必須為已註冊的 widget type ID，不存在回傳 404 |
| context | 選填。`edit`（預設）/ `embed` |

#### 商業邏輯

- 透過 ID 從全域已註冊 widget 列表中查找。
- 根據 `context` 參數決定回傳欄位範圍。

#### 副作用

- 無。

---

### 2.3 Encode 端點 (RPC)

**端點**：`POST /wp/v2/widget-types/{id}/encode`

#### 權限檢查

- 同上，需 `edit_theme_options`。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。必須為已註冊的 widget type ID |
| instance | 選填。現有 instance（encoded + hash） |
| form_data | 選填。URL-encoded 表單資料字串 |

#### 商業邏輯

1. 用於處理小工具設定表單的提交。
2. 若提供 encoded instance，透過 `hash_equals` 驗證其完整性。
3. 呼叫 widget 的 `update()` 方法處理新的設定值。
4. 回傳更新後的 instance（含 encoded、hash、raw）與 rendered form HTML。

#### 副作用

- 無（此為 RPC 風格端點，不直接修改 sidebar 中的小工具）。

---

### 2.4 Render 端點

**端點**：`POST /wp/v2/widget-types/{id}/render`

#### 權限檢查

- 同上，需 `edit_theme_options`。

#### 商業邏輯

- 將小工具渲染結果包裹在 iframe HTML 中回傳。
- 用於編輯器中的小工具預覽。

#### 副作用

- 無。

---

## 3. 回應格式

### 各 Context 包含欄位

| 欄位 | edit | embed | 說明 |
|------|:----:|:-----:|------|
| id | OK | OK | 小工具類型唯一識別碼（如 `text`、`calendar`） |
| name | OK | OK | 顯示名稱 |
| description | OK | -- | 描述文字 |
| is_multi | OK | -- | 是否支援多實例 |
| classname | OK | -- | CSS class 名稱 |

### Encode 端點回應

```json
{
  "instance": {
    "encoded": "base64-string",
    "hash": "verification-hash",
    "raw": { "title": "..." }
  },
  "form": "<p><label>Title...</label></p>"
}
```

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | Encode 端點 | `POST /widget-types/{id}/encode` 處理表單提交並回傳新 instance | 未測試 |
| G-02 | Render 端點 | `POST /widget-types/{id}/render` 回傳 iframe 包裹的渲染結果 | 未測試 |
| G-03 | hash_equals 驗證 | Encode 端點中的 instance 完整性驗證 | 未測試 |
| G-04 | 字母排序 | LIST 結果依字母順序排序 | 未測試排序順序 |
| G-05 | $wp_registered_widgets 來源 | 資料來自全域變數而非資料庫 | 未測試 |

### Feature 已涵蓋且與內部邏輯一致

- 僅 Administrator 可存取（Subscriber/Contributor/Author/Editor 皆被拒絕）
- 唯讀資源特性
- 不存在的 widget type 回傳 404
- context 欄位控制（edit/embed）
- 回應包含 id、name、description、is_multi、classname 欄位
