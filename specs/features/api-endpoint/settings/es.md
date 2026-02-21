# 網站設定 (Settings) — Event Storming

參考: https://developer.wordpress.org/rest-api/reference/settings/

## Actor（角色）

| 角色 | 說明 | 設定相關能力 |
|------|------|-------------|
| Administrator | 系統管理員 | manage_options — 可讀取與更新所有設定 |
| Editor | 編輯 | 無 manage_options，無法存取設定 |
| Author | 作者 | 無 manage_options，無法存取設定 |
| Contributor | 投稿者 | 無 manage_options，無法存取設定 |
| Subscriber | 訂閱者 | 無 manage_options，無法存取設定 |

## Aggregate: Settings（設定聚合）

### 屬性

| 欄位 | 型別 | 說明 |
|------|------|------|
| title | string | 網站標題 |
| description | string | 網站副標題（tagline） |
| url | URI | 網站位址 |
| email | email | 管理員電子郵件 |
| timezone | string | 時區字串（如 Asia/Taipei） |
| date_format | string | 日期格式（如 Y-m-d） |
| time_format | string | 時間格式（如 H:i） |
| start_of_week | integer | 每週起始日（0=星期日 ~ 6=星期六） |
| language | string | 語系代碼（如 zh_TW, en_US） |
| use_smilies | boolean | 是否將表情符號轉為圖片 |
| default_category | integer | 預設分類 ID |
| default_post_format | string | 預設文章格式 |
| posts_per_page | integer | 每頁顯示文章數 |
| show_on_front | string | 首頁顯示方式（posts 或 page） |
| page_on_front | integer | 靜態首頁 ID |
| page_for_posts | integer | 文章頁面 ID |
| default_ping_status | string | 預設 Pingback 狀態（open/closed） |
| default_comment_status | string | 預設留言狀態（open/closed） |
| site_logo | integer | 網站 Logo 附件 ID |
| site_icon | integer | 網站圖示附件 ID |

## Commands（命令）

### UpdateSettings 更新設定

- **端點**: `POST /wp/v2/settings`
- **認證**: 必須（僅 Administrator）
- **能力**: manage_options
- **參數**: 所有設定欄位皆為可選（PATCH 語意，僅更新傳入的欄位）
- **前置條件**:
  - 用戶已認證
  - 用戶具備 manage_options 能力（僅 Administrator）
  - email 必須為有效電子郵件格式
  - timezone 必須為有效時區字串
  - start_of_week 必須介於 0~6
  - show_on_front 必須為 "posts" 或 "page"
  - default_ping_status 必須為 "open" 或 "closed"
  - default_comment_status 必須為 "open" 或 "closed"
- **後置條件**:
  - 傳入的設定欄位已更新
  - 未傳入的設定欄位保持不變
  - 回傳完整的設定物件

## Queries（查詢）

### GetSettings 取得設定

- **端點**: `GET /wp/v2/settings`
- **認證**: 必須（僅 Administrator）
- **能力**: manage_options
- **前置條件**:
  - 用戶已認證
  - 用戶具備 manage_options 能力（僅 Administrator）
- **後置條件**:
  - 回傳所有設定欄位的完整物件

## 業務規則

### R1: 僅 Administrator 可存取
- 設定端點的所有操作（GET/POST）皆需要 manage_options 能力
- 在預設 WordPress 角色中，僅 Administrator 擁有此能力

### R2: PATCH 語意更新
- 更新設定時僅需傳入要變更的欄位
- 未傳入的欄位保持原值不變
- 回傳值為更新後的完整設定物件

### R3: 欄位驗證
- email: 必須為有效的電子郵件地址
- timezone: 必須為 PHP 支援的時區字串
- start_of_week: 整數，範圍 0~6
- show_on_front: 僅接受 "posts" 或 "page"
- default_ping_status / default_comment_status: 僅接受 "open" 或 "closed"
