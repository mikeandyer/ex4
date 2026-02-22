> **參考用途聲明**
>
> 本內部邏輯文件僅作為**既有 WordPress 框架的行為參考**。本專案使用 Next.js 全面重新建構（replica）WordPress 的完整框架功能，並非直接使用或擴展 WordPress。
>
> 在進行系統 Event Storming Kickoff 及後續開發時，**請勿直接採用 WordPress 專有的函式名稱或術語**（如 `wp_insert_post`、`wp_slash`、`WP_REST_Controller` 等）。應以本專案自身的領域語言與架構來定義對應的概念與實作。
>
> 本文件記錄的 WordPress 行為僅供理解「原始系統的行為邏輯」，作為需求分析與行為對照的依據。

---

# 網站設定 (Settings) — WordPress 內部邏輯

> 來源：WordPress Core `wp-includes/rest-api/endpoints/class-wp-rest-settings-controller.php`

---

## 目錄

1. [權限模型](#1-權限模型)
2. [各操作內部邏輯](#2-各操作內部邏輯)
   - 2.1 [讀取設定 (GET)](#21-讀取設定-get)
   - 2.2 [更新設定 (UPDATE)](#22-更新設定-update)
3. [回應格式](#3-回應格式)
4. [與 Feature 規格的差異](#4-與-feature-規格的差異)

---

## 1. 權限模型

Settings 端點僅限 Administrator 存取，所有操作均需 `manage_options` capability。

| 操作 | Subscriber | Contributor | Author | Editor | Administrator |
|------|:----------:|:-----------:|:------:|:------:|:-------------:|
| 讀取設定 (GET) | -- | -- | -- | -- | OK |
| 更新設定 (UPDATE) | -- | -- | -- | -- | OK |

### WordPress Capability 對照

| Capability | 觸發時機 |
|------------|---------|
| `manage_options` | 讀取或更新任何設定項目 |

---

## 2. 各操作內部邏輯

### 2.1 讀取設定 (GET)

**端點**：`GET /wp/v2/settings`

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `manage_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

- 無特殊輸入參數。此端點回傳所有已註冊且 `show_in_rest=true` 的設定。

#### 商業邏輯

1. 遍歷所有已註冊的設定項目（透過 `get_registered_settings()`），僅處理 `show_in_rest=true` 的項目。
2. 對每個設定項目：
   - 先套用 `rest_pre_get_setting` filter，若 filter 回傳非 `null` 值則使用 filter 結果。
   - 若 filter 未介入，呼叫 `get_option()` 取得設定值。
3. 將取得的值依據 schema 定義進行型別轉換（sanitize）。
4. 回傳所有設定項目的 key-value 物件。

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 讀取 | `rest_pre_get_setting` filter | 每個設定項目讀取前觸發，可攔截並覆寫預設值 |

---

### 2.2 更新設定 (UPDATE)

**端點**：`POST /wp/v2/settings`（PATCH 語意）

#### 權限檢查

1. 使用者必須已認證，否則回傳 401。
2. 使用者必須擁有 `manage_options` capability（僅 Administrator），否則回傳 403。

#### 輸入驗證

| 欄位 | 規則 |
|------|------|
| email | 必須為有效 email 格式，空字串不允許 |
| timezone | 必須為有效的 PHP 時區字串 |
| start_of_week | 必須為 0 到 6 的整數 |
| show_on_front | 必須為 enum：`posts` 或 `page` |
| default_comment_status | 必須為 enum：`open` 或 `closed` |
| default_ping_status | 必須為 enum：`open` 或 `closed` |

#### 商業邏輯

1. 採用 **PATCH 語意**：僅更新請求中提供的欄位，未提供的欄位保持不變。
2. 遍歷請求參數，僅處理與已註冊設定匹配的項目。
3. 對每個待更新的設定項目：
   - 先套用 `rest_pre_update_setting` filter，若 filter 回傳非原始值則使用 filter 結果。
   - 若值為 `null`：呼叫 `delete_option()` 移除該設定。
   - 若值為非 `null`：呼叫 `update_option()` 更新設定。
4. 更新完成後，重新讀取所有設定並回傳完整的設定物件（與 GET 回應格式相同）。

#### 副作用

| 階段 | Hook / 事件 | 說明 |
|------|------------|------|
| 更新前 | `rest_pre_update_setting` filter | 每個設定項目更新前觸發，可攔截並修改寫入值 |
| 更新中 | `update_option_{option}` action | WordPress Core 內部，每個 option 更新時觸發 |
| 刪除中 | `delete_option_{option}` action | 當設定值為 null 時觸發 |

---

## 3. 回應格式

### 設定欄位一覽

Settings 端點不使用 context 參數，始終回傳所有已註冊的設定欄位。

| 欄位 | 型別 | 說明 |
|------|------|------|
| title | string | 網站標題 |
| description | string | 網站副標題（tagline） |
| url | string (URL) | 網站 URL |
| email | string (email) | 管理員電子郵件 |
| timezone | string | 時區字串（如 `Asia/Taipei`） |
| date_format | string | PHP 日期格式字串 |
| time_format | string | PHP 時間格式字串 |
| start_of_week | integer | 每週起始日（0=Sunday, 1=Monday, ..., 6=Saturday） |
| language | string | 語系代碼（如 `zh_TW`） |
| use_smilies | boolean | 是否將表情符號轉為圖片 |
| default_category | integer | 預設文章分類 ID |
| default_post_format | string | 預設文章格式 |
| posts_per_page | integer | 每頁顯示文章數 |
| show_on_front | string | 首頁顯示方式（`posts` 或 `page`） |
| page_on_front | integer | 靜態首頁的頁面 ID（0 表示無） |
| page_for_posts | integer | 文章頁面的頁面 ID（0 表示無） |
| default_ping_status | string | 預設 Pingback 狀態（`open` 或 `closed`） |
| default_comment_status | string | 預設留言狀態（`open` 或 `closed`） |
| site_logo | integer | 網站 Logo 的 attachment ID（0 表示無） |
| site_icon | integer | 網站圖示的 attachment ID（0 表示無） |

---

## 4. 與 Feature 規格的差異

### Feature 未涵蓋的內部邏輯

| 編號 | 差異項目 | WordPress Core 行為 | 目前規格狀態 |
|------|---------|-------------------|------------|
| G-01 | `rest_pre_get_setting` filter | 讀取每個設定前可透過 filter 攔截並覆寫 | 未測試 |
| G-02 | `rest_pre_update_setting` filter | 更新每個設定前可透過 filter 攔截並修改 | 未測試 |
| G-03 | null 值刪除設定 | 更新時傳入 `null` 會呼叫 `delete_option()` 移除設定 | 未測試 |
| G-04 | 自訂 show_in_rest 設定 | 僅 `show_in_rest=true` 的設定才會出現在 API 中 | 未測試 |
| G-05 | 更新回應格式 | 更新後回傳完整設定物件 | 已部分覆蓋（有驗證回傳包含所有欄位） |
| G-06 | posts_per_page 邊界值 | posts_per_page 的最小/最大值限制 | 未測試 |
| G-07 | language 驗證 | 語系代碼的有效性驗證 | 未測試（僅測試正常值 `zh_TW`） |
| G-08 | date_format / time_format 驗證 | 格式字串的有效性（WP Core 實際上不嚴格驗證） | 未測試 |
| G-09 | page_on_front / page_for_posts 驗證 | 指定的頁面 ID 是否存在 | 未測試 |
| G-10 | site_logo / site_icon 驗證 | 指定的 attachment ID 是否存在且為有效圖片 | 未測試（僅測試設定與清除） |

### Feature 已涵蓋且與內部邏輯一致

- 僅 Administrator 可讀取與更新設定（Subscriber/Contributor/Author/Editor 皆被拒絕）
- email 格式驗證（無效格式、空字串）
- timezone 有效性驗證
- start_of_week 範圍驗證（0-6）
- show_on_front enum 驗證（posts/page）
- default_comment_status / default_ping_status enum 驗證（open/closed）
- PATCH 語意（僅更新提供的欄位，未提供的保持不變）
- 多欄位同時更新
- site_logo / site_icon 設定與清除（設為 0）
