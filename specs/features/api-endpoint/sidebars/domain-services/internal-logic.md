> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 側邊欄 (Sidebars) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-sidebars-controller.php`

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [列表 (LIST)](#21-列表-list)
   - 2.2 [讀取 (GET)](#22-讀取-get)
   - 2.3 [更新 (UPDATE)](#23-更新-update)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

Sidebars 端點僅限 Administrator 存取，所有操作均需 `edit_theme_options` capability。

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 列表側邊欄 | -- | -- | -- | -- | OK |
| 讀取側邊欄 | -- | -- | -- | -- | OK |
| 更新側邊欄 | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `edit_theme_options` | 所有側邊欄操作的基礎權限 |

---

## 2. 各操作內部邏輯

### 2.1 列表 (LIST)

**端點**：`GET /wp/v2/sidebars`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 參數 | 規則 |
|------|------|
| context | 選填。`view`（預設）/ `edit` / `embed` |

#### 商業邏輯

1. 遍歷 `wp_get_sidebars_widgets()` 取得所有已註冊的 sidebar。
2. 僅回傳 `show_in_rest=true` 的 sidebar（部分內部 sidebar 可能被隱藏）。
3. `wp_inactive_widgets` 被視為一般 sidebar 處理。
4. 無分頁機制，一次回傳所有結果。

#### 副作用

- 無。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/sidebars/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。sidebar 必須存在，不存在回傳 404 |
| context | 選填。`view`（預設）/ `edit` / `embed` |

#### 商業邏輯

- 透過 ID 從已註冊 sidebar 列表中查找。
- 回傳 sidebar 的完整資訊，包含其所含的 widgets 陣列。
- 根據 `context` 參數決定回傳欄位範圍。

#### 副作用

- 無。

---

### 2.3 更新 (UPDATE)

**端點**：`POST /wp/v2/sidebars/{id}` 或 `PUT /wp/v2/sidebars/{id}` 或 `PATCH /wp/v2/sidebars/{id}`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `edit_theme_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| id | 必填。sidebar 必須存在，不存在回傳 404 |
| widgets | 選填。字串陣列，每個元素為 widget ID |

#### 商業邏輯

1. 更新主要用途為**小工具排序**——設定 sidebar 中的 widget 列表與順序。
2. 處理 widgets 陣列時：
   - 指定的 widgets 會被**從其他 sidebar 中移除**（一個 widget 只能存在於一個 sidebar）。
   - 原本在此 sidebar 中但**未出現在新 widgets 陣列**的 widget 會被移至 `wp_inactive_widgets`。
   - 按新 widgets 陣列的順序設定排列。
3. 透過 `wp_set_sidebars_widgets()` 寫入更新後的配置。
4. 空陣列 `[]` 表示移除所有 widget（全部移至 `wp_inactive_widgets`）。

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 更新中 | `wp_set_sidebars_widgets` 內部 | 更新 sidebar-widget 對應關係 |

---

## 3. 回應格式

### 各 Context 包含欄位

| 欄位 | view | edit | embed | 說明 |
|------|:----:|:----:|:-----:|------|
| id | OK | OK | OK | sidebar 唯一識別碼（如 `sidebar-1`） |
| name | OK | OK | OK | 顯示名稱 |
| description | OK | OK | -- | 描述文字 |
| class | OK | OK | -- | CSS class 名稱 |
| before_widget | OK | OK | -- | widget 前置 HTML 模板 |
| after_widget | OK | OK | -- | widget 後置 HTML 模板 |
| before_title | OK | OK | -- | 標題前置 HTML 模板 |
| after_title | OK | OK | -- | 標題後置 HTML 模板 |
| status | OK | OK | -- | 狀態：`active`（有 widget）或 `inactive`（無 widget） |
| widgets | OK | OK | -- | 所含 widget ID 陣列 |

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | Widget 跨 sidebar 移動 | 更新 sidebar-A 的 widgets 時，若包含 sidebar-B 的 widget，該 widget 會從 sidebar-B 移除 | 未測試（僅測試新增與排序） |
| G-02 | 省略的 widget 自動移至停用區 | 原本在 sidebar 中但未出現在新 widgets 陣列中的 widget 自動移至 `wp_inactive_widgets` | 未測試 |
| G-03 | show_in_rest 篩選 | 部分 sidebar 可能設定 `show_in_rest=false` 而不出現在 API 中 | 未測試 |
| G-04 | `wp_inactive_widgets` 作為 sidebar | 停用小工具區被視為一般 sidebar，可被查詢和更新 | 未明確測試（widgets 測試中有觸及） |
| G-05 | before/after_widget 模板 | 含有佔位符（如 `%2$s`）的 HTML 模板字串 | 已覆蓋（有驗證不為空，未驗證具體格式） |
| G-06 | status 推導邏輯 | `active` = 有 widget；`inactive` = 無 widget（由 widget 列表推導） | 已部分覆蓋（有測試 active 和 inactive） |

### Feature 已涵蓋且與內部邏輯一致

- 僅 Administrator 可存取（Subscriber/Contributor/Author/Editor 皆被拒絕）
- 不存在的 sidebar 回傳 404
- 回應包含完整欄位（id、name、description、class、before/after_widget、before/after_title、status、widgets）
- 更新小工具排序功能
- 移除所有小工具（空陣列）
- 更新一個 sidebar 不影響其他 sidebar
- context 欄位控制（view/edit/embed）
