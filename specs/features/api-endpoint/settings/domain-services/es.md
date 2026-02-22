# Event Storming: Settings Domain Services

> 本 ES 探索的是 Settings 的 **Domain Services（領域服務）**，對應父層 API endpoints 的內部邏輯。
> 父層 API endpoints 定義於 `specs/features/api-endpoint/settings/` 下各 `.feature` 檔案。

---

## Actors

- **SettingsController** [系統]: Settings REST API 控制器。負責接收 HTTP 請求、完成基本認證，並將已解析的請求者身份（`requester_id`、`requester_role`）連同業務參數一起委派給對應的 Domain Service 執行。

---

## Aggregates

### SiteSettings
> 網站全域設定記錄，以 key-value 形式持久化。每個設定項目代表網站的一項配置（如標題、時區、留言預設狀態等）。Settings 端點不使用 context 參數，始終回傳所有已註冊的設定欄位。

| 屬性 | 說明 |
|------|------|
| `title` | 網站標題 |
| `description` | 網站副標題（tagline） |
| `url` | 網站 URL |
| `email` | 管理員電子郵件 |
| `timezone` | 時區字串（如 `Asia/Taipei`） |
| `date_format` | 日期格式字串 |
| `time_format` | 時間格式字串 |
| `start_of_week` | 每週起始日（0=Sunday, 1=Monday, ..., 6=Saturday） |
| `language` | 語系代碼（如 `zh_TW`） |
| `use_smilies` | 是否將表情符號轉為圖片（布林值） |
| `default_category` | 預設文章分類 ID |
| `default_post_format` | 預設文章格式 |
| `posts_per_page` | 每頁顯示文章數 |
| `show_on_front` | 首頁顯示方式（`posts` 或 `page`） |
| `page_on_front` | 靜態首頁的頁面 ID（0 表示無） |
| `page_for_posts` | 文章頁面的頁面 ID（0 表示無） |
| `default_ping_status` | 預設 Pingback 狀態（`open` 或 `closed`） |
| `default_comment_status` | 預設留言狀態（`open` 或 `closed`） |
| `site_logo` | 網站 Logo 的 attachment ID（0 表示無） |
| `site_icon` | 網站圖示的 attachment ID（0 表示無） |

---

## Get Settings 領域服務

> 描述父層 `GetSettings` Query 的內部系統流程，拆解為 2 個獨立的 Domain Service。

### Commands

#### CheckSettingsReadPermissions
- **Actor**: SettingsController
- **Aggregate**: SiteSettings
- **參數**: requester_id, requester_role
- **Description**:
  - What: 系統驗證請求者是否具備讀取網站設定的權限。僅 Administrator 角色可存取設定。
  - Why: 網站設定包含敏感配置資訊（如管理員信箱），需嚴格限制存取權限，確保僅最高權限管理者可查看。
  - When: SettingsController 收到讀取設定的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ReadAllSettings
- **Actor**: SettingsController
- **Aggregate**: SiteSettings
- **參數**: requester_id, requester_role
- **Description**:
  - What: 系統讀取所有已註冊的設定項目，回傳完整的設定 key-value 物件。
  - Why: 讓控制器能回傳網站的所有配置項目，供管理介面展示與管理。
  - When: 系統需讀取網站全部設定。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無狀態變更（唯讀操作）
  - 回傳所有設定項目：`title`、`description`、`url`、`email`、`timezone`、`date_format`、`time_format`、`start_of_week`、`language`、`use_smilies`、`default_category`、`default_post_format`、`posts_per_page`、`show_on_front`、`page_on_front`、`page_for_posts`、`default_ping_status`、`default_comment_status`、`site_logo`、`site_icon`

---

## Update Settings 領域服務

> 描述父層 `UpdateSettings` Command 的內部系統流程，拆解為 3 個獨立的 Domain Service。

### Commands

#### CheckSettingsWritePermissions
- **Actor**: SettingsController
- **Aggregate**: SiteSettings
- **參數**: requester_id, requester_role
- **Description**:
  - What: 系統驗證請求者是否具備更新網站設定的權限。僅 Administrator 角色可更新設定。
  - Why: 網站設定的變更會影響整個網站的行為，需確保僅最高權限管理者可執行更新操作。
  - When: SettingsController 收到更新設定的請求並完成認證後，呼叫本服務驗證請求者的權限。

##### Rules
- 前置（狀態）:
  - `requester_id` 對應的用戶必須為已認證用戶（匿名請求不得進入本服務），否則操作失敗（authentication required）
  - `requester_role` 必須為 Administrator，否則操作失敗（permission denied）
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 無

---

#### ValidateSettingsInput
- **Actor**: SettingsController
- **Aggregate**: SiteSettings
- **參數**: email, timezone, start_of_week, show_on_front, default_comment_status, default_ping_status
- **Description**:
  - What: 系統驗證更新設定請求中各欄位的有效性，包含 email 格式、timezone 有效性、start_of_week 範圍、show_on_front 枚舉值、default_comment_status 與 default_ping_status 枚舉值。
  - Why: 在實際寫入前確保所有輸入合法，避免產生無效的網站配置。
  - When: 系統需驗證更新設定請求的輸入參數合法性。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - `email` 若提供，必須為有效 email 格式，不得為空字串，否則操作失敗（invalid email address）
  - `timezone` 若提供，必須為有效的時區字串，否則操作失敗（invalid timezone）
  - `start_of_week` 若提供，必須為 0 到 6 的整數，否則操作失敗（start_of_week must be between 0 and 6）
  - `show_on_front` 若提供，必須為 `posts` 或 `page`，否則操作失敗（show_on_front must be posts or page）
  - `default_comment_status` 若提供，必須為 `open` 或 `closed`，否則操作失敗（default_comment_status must be open or closed）
  - `default_ping_status` 若提供，必須為 `open` 或 `closed`，否則操作失敗（default_ping_status must be open or closed）
- 後置（狀態）:
  - 無

---

#### ApplySettingsUpdate
- **Actor**: SettingsController
- **Aggregate**: SiteSettings
- **參數**: title, description, url, email, timezone, date_format, time_format, start_of_week, language, use_smilies, default_category, default_post_format, posts_per_page, show_on_front, page_on_front, page_for_posts, default_ping_status, default_comment_status, site_logo, site_icon（皆為 nullable）
- **Description**:
  - What: 系統對網站設定執行部分更新（PATCH 語意），僅更新請求中提供的欄位，未提供的欄位保持不變。更新完成後回傳完整的設定物件。
  - Why: 實現 PATCH 語義，讓管理者只需傳入要變更的設定項目，減少請求負擔並避免意外覆蓋未修改的設定。
  - When: 系統需對網站設定執行部分更新。

##### Rules
- 前置（狀態）:
  - 無
- 前置（參數）:
  - 無
- 後置（狀態）:
  - 僅請求中提供的欄位被更新，未提供的欄位保持原值
  - 可同時更新多個欄位
  - `site_logo` 設為 0 時表示清除網站 Logo
  - `site_icon` 設為 0 時表示清除網站圖示
  - 更新完成後回傳完整的設定物件（與 GetSettings 回應格式相同）

---

## API Endpoints 對應關係

| Domain Service | 對應 API Endpoint Feature | HTTP 方法 |
|----------------|--------------------------|-----------|
| CheckSettingsReadPermissions | `settings-get-settings.feature` | GET `/wp/v2/settings` |
| ReadAllSettings | `settings-get-settings.feature` | GET `/wp/v2/settings` |
| CheckSettingsWritePermissions | `settings-update-settings.feature` | POST `/wp/v2/settings` |
| ValidateSettingsInput | `settings-update-settings.feature` | POST `/wp/v2/settings` |
| ApplySettingsUpdate | `settings-update-settings.feature` | POST `/wp/v2/settings` |
