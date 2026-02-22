> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 佈景主題 (Themes) — WordPress 內部邏輯

> 來源：WordPress Core `class-wp-rest-themes-controller.php`
>
> 此控制器為**唯讀**端點，僅提供 List 與 Get 操作，不支援建立、更新或刪除。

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
| 查看 active 佈景主題 | OK | OK | OK | OK | OK |
| 查看 inactive 佈景主題 | -- | -- | -- | -- | OK |
| 篩選 status=inactive | -- | -- | -- | -- | OK |
| 列表（預設不帶 status） | OK (僅 active) | OK (僅 active) | OK (僅 active) | OK (僅 active) | OK (全部) |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `edit_posts` | 查看啟用中（active）佈景主題的基礎權限（Contributor+） |
| `switch_themes` | 查看未啟用（inactive）佈景主題（通常僅 Administrator） |

### 認證需求

- 所有佈景主題操作**均需認證**，未認證用戶回傳 401。
- 這與 Posts、Categories 等公開可讀的端點不同。

---

## 2. 各操作內部邏輯

### 2.1 列表 (LIST)

**端點**：`GET /wp/v2/themes`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 查看 active 佈景主題：需具備 `edit_posts` capability（Contributor+）。
3. 篩選 `status=inactive`：需具備 `switch_themes` capability（Administrator），否則回傳 403。
4. 未帶 status 參數時：
   - 非 Administrator 用戶：僅回傳 active 佈景主題。
   - Administrator 用戶：回傳所有佈景主題（active + inactive）。

#### 輸入驗證

| 參數 | 型別 | 預設值 | 說明 |
|------|------|--------|------|
| status | string | -- | `active` 或 `inactive`，選填 |

- 不支援分頁參數（`page`、`per_page`），回傳完整列表。
- 不支援排序參數。

#### 商業邏輯

1. 呼叫 `wp_get_themes()` 取得所有已安裝的佈景主題。
2. 根據 `status` 參數篩選：
   - `active`：僅回傳當前啟用的佈景主題。
   - `inactive`：回傳所有非啟用的佈景主題。
   - 未指定：依權限決定回傳範圍。
3. 逐一呼叫 `prepare_item_for_response` 組裝回應物件。
4. `theme_supports` 欄位**僅對 active 佈景主題有效**，inactive 佈景主題不回傳此欄位的實際值。

#### 副作用

- 無。唯讀操作。

---

### 2.2 讀取 (GET)

**端點**：`GET /wp/v2/themes/<stylesheet>`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 若佈景主題為 active：需具備 `edit_posts` capability（Contributor+）。
3. 若佈景主題為 inactive：需具備 `switch_themes` capability（Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| stylesheet | 必填。必須為已安裝的佈景主題 stylesheet 名稱，否則回傳 404（`theme not found`）。 |
| context | 選填。`view`（預設）/ `edit` / `embed`。 |

- 空字串 stylesheet 回傳 404。

#### 商業邏輯

1. 透過 `wp_get_theme($stylesheet)` 取得佈景主題物件。
2. 驗證佈景主題是否存在（`$theme->exists()`），不存在回傳 404。
3. 判斷佈景主題 status（active/inactive），據此檢查權限。
4. 子佈景主題判斷：
   - 若 `stylesheet` 與 `template` 不同，則為子佈景主題。
   - `template` 欄位指向父佈景主題的 stylesheet。
   - 非子佈景主題的 `template` 等於自身的 `stylesheet`。
5. `theme_supports` 欄位僅對 active 佈景主題回傳實際功能支援資訊。
6. 根據 `context` 參數過濾回傳欄位。

#### 副作用

- 無。

---

## 3. 回應格式

### 各 Context 回傳欄位總覽

| 欄位 | 型別 | view | edit | embed | 說明 |
|------|------|:----:|:----:|:-----:|------|
| stylesheet | string | OK | OK | OK | 佈景主題 stylesheet 識別碼（唯一） |
| template | string | OK | OK | OK | 父佈景主題 stylesheet（子佈景主題適用） |
| name | object | OK | OK | OK | view/embed: `{rendered}`；edit: `{rendered, raw}` |
| status | string | OK | OK | -- | `active` / `inactive` |
| is_block_theme | boolean | OK | OK | -- | 是否為區塊佈景主題 |
| version | string | OK | OK | -- | 版本號 |
| requires_wp | string | OK | OK | -- | 最低 WordPress 版本需求 |
| requires_php | string | OK | OK | -- | 最低 PHP 版本需求 |
| screenshot | string (URI) | OK | OK | -- | 佈景主題截圖 URL |
| author | object | OK | OK | -- | view: `{rendered}`；edit: `{rendered, raw}` |
| description | object | OK | OK | -- | view: `{rendered}`；edit: `{rendered, raw}` |
| tags | object | OK | OK | -- | view: `{rendered}`；edit: `{rendered, raw}` |
| theme_supports | object | OK | OK | -- | 佈景主題支援的功能（僅 active 有效） |
| stylesheet_uri | string (URI) | OK | OK | -- | stylesheet 目錄 URI |
| template_uri | string (URI) | OK | OK | -- | template 目錄 URI |

### embed Context 精簡欄位

embed context 僅包含：`stylesheet`、`template`、`name`。

### edit Context

edit context 回傳所有欄位，且 `name`、`description`、`author`、`tags` 包含 `raw` 值。

---

## 4. 與 Feature 規格的差異

以下列出 WordPress Core 原始碼中的行為，但目前 Feature 檔案**尚未覆蓋**的項目：

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | Contributor 認證權限 | Contributor 具備 `edit_posts`，可查看 active 佈景主題 | 列表操作未測試 Contributor（僅 GET 有測試） |
| G-02 | edit context 權限 | edit context 未限定額外權限，但回傳 raw 值 | 已測試 edit context 欄位，但未測試非 Admin 角色使用 edit context |
| G-03 | stylesheet_uri / template_uri | 回應包含 stylesheet 與 template 的目錄 URI | **未測試** |
| G-04 | name.raw / description.raw / author.raw | edit context 回傳 raw 值 | **未驗證 raw 值內容**（僅驗證欄位存在） |
| G-05 | theme_supports 對 inactive 主題的行為 | inactive 佈景主題的 theme_supports 不回傳實際值 | **未測試**（僅測試 active 主題的 theme_supports） |
| G-06 | Administrator 預設列表行為 | Administrator 不帶 status 時回傳所有（active + inactive） | 已測試 |
| G-07 | 無分頁支援 | 佈景主題列表不支援分頁，回傳全部結果 | **未測試**分頁參數被忽略的行為 |
| G-08 | Subscriber 的列表能力 | WP Core 中 Subscriber 不具備 `edit_posts`，但 Feature 顯示 Subscriber 可查看列表 | 規格行為與 WP Core 可能存在差異，需確認 |
