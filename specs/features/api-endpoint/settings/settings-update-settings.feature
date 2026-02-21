Feature: 更新網站設定
  作為 Administrator
  我想要更新網站的設定
  以便自訂網站的基本配置

  # 參考: https://developer.wordpress.org/rest-api/reference/settings/#update-a-settings

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 manage_options 能力

    Example: 未認證用戶無法更新設定
      When 未認證用戶更新網站設定：
        | title      |
        | New Title  |
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法更新設定
      Given 用戶 "Alice" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Alice" 更新網站設定：
        | title      |
        | New Title  |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新設定
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 更新網站設定：
        | title      |
        | New Title  |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新設定
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      When 用戶 "Charlie" 更新網站設定：
        | title      |
        | New Title  |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法更新設定
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 更新網站設定：
        | title      |
        | New Title  |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 基本欄位更新（PATCH 語意）
  # ==========================================================

  Rule: 後置（更新）- Administrator 可更新網站標題與副標題

    Example: 更新網站標題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | title      | description |
        | Old Title  | Old Tagline |
      When 用戶 "Admin" 更新網站設定：
        | title      |
        | New Title  |
      Then 操作成功
      And 設定 "title" 應為 "New Title"
      And 設定 "description" 應為 "Old Tagline"

    Example: 更新網站副標題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | title      | description |
        | My Site    | Old Tagline |
      When 用戶 "Admin" 更新網站設定：
        | description   |
        | New Tagline   |
      Then 操作成功
      And 設定 "description" 應為 "New Tagline"
      And 設定 "title" 應為 "My Site"

  Rule: 後置（更新）- Administrator 可更新管理員信箱

    Example: 更新管理員電子郵件
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | email             |
        | old@example.com   |
      When 用戶 "Admin" 更新網站設定：
        | email             |
        | new@example.com   |
      Then 操作成功
      And 設定 "email" 應為 "new@example.com"

  Rule: 後置（更新）- Administrator 可更新時區與日期時間格式

    Example: 更新時區
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | timezone      |
        | Asia/Taipei   |
      Then 操作成功
      And 設定 "timezone" 應為 "Asia/Taipei"

    Example: 更新日期格式
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | date_format |
        | d/m/Y       |
      Then 操作成功
      And 設定 "date_format" 應為 "d/m/Y"

    Example: 更新時間格式
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | time_format |
        | g:i A       |
      Then 操作成功
      And 設定 "time_format" 應為 "g:i A"

  Rule: 後置（更新）- Administrator 可更新每週起始日

    Example: 更新每週起始日為星期一
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | start_of_week |
        | 1             |
      Then 操作成功
      And 設定 "start_of_week" 應為 1

  Rule: 後置（更新）- Administrator 可更新語系

    Example: 更新語系為繁體中文
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | language |
        | zh_TW    |
      Then 操作成功
      And 設定 "language" 應為 "zh_TW"

  # ==========================================================
  # 布林與整數設定更新
  # ==========================================================

  Rule: 後置（更新）- Administrator 可更新布林與顯示相關設定

    Example: 更新 use_smilies
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | use_smilies |
        | false       |
      Then 操作成功
      And 設定 "use_smilies" 應為 false

    Example: 更新預設分類
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | default_category |
        | 5                |
      Then 操作成功
      And 設定 "default_category" 應為 5

    Example: 更新預設文章格式
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | default_post_format |
        | aside               |
      Then 操作成功
      And 設定 "default_post_format" 應為 "aside"

    Example: 更新每頁顯示文章數
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | posts_per_page |
        | 20             |
      Then 操作成功
      And 設定 "posts_per_page" 應為 20

  # ==========================================================
  # 首頁顯示設定
  # ==========================================================

  Rule: 後置（更新）- Administrator 可更新首頁顯示方式

    Example: 將首頁設為靜態頁面
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | show_on_front | page_on_front | page_for_posts |
        | page          | 10            | 12             |
      Then 操作成功
      And 設定 "show_on_front" 應為 "page"
      And 設定 "page_on_front" 應為 10
      And 設定 "page_for_posts" 應為 12

    Example: 將首頁設為最新文章
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | show_on_front |
        | posts         |
      Then 操作成功
      And 設定 "show_on_front" 應為 "posts"

  # ==========================================================
  # 留言與 Pingback 預設
  # ==========================================================

  Rule: 後置（更新）- Administrator 可更新預設留言與 Pingback 狀態

    Example: 更新預設留言狀態為 closed
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | default_comment_status |
        | closed                 |
      Then 操作成功
      And 設定 "default_comment_status" 應為 "closed"

    Example: 更新預設 Pingback 狀態為 closed
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | default_ping_status |
        | closed              |
      Then 操作成功
      And 設定 "default_ping_status" 應為 "closed"

  # ==========================================================
  # Logo 與 Icon
  # ==========================================================

  Rule: 後置（更新）- Administrator 可更新 site_logo 與 site_icon

    Example: 更新網站 Logo
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | site_logo |
        | 99        |
      Then 操作成功
      And 設定 "site_logo" 應為 99

    Example: 更新網站圖示
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | site_icon |
        | 88        |
      Then 操作成功
      And 設定 "site_icon" 應為 88

    Example: 清除網站 Logo（設為 0）
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | site_logo |
        | 99        |
      When 用戶 "Admin" 更新網站設定：
        | site_logo |
        | 0         |
      Then 操作成功
      And 設定 "site_logo" 應為 0

  # ==========================================================
  # 多欄位同時更新
  # ==========================================================

  Rule: 後置（更新）- 支援同時更新多個欄位

    Example: 同時更新標題、副標題與信箱
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | title     | description | email             |
        | Old Site  | Old Tag     | old@example.com   |
      When 用戶 "Admin" 更新網站設定：
        | title     | description | email             |
        | New Site  | New Tag     | new@example.com   |
      Then 操作成功
      And 設定 "title" 應為 "New Site"
      And 設定 "description" 應為 "New Tag"
      And 設定 "email" 應為 "new@example.com"

  # ==========================================================
  # 驗證：email
  # ==========================================================

  Rule: 前置（驗證）- email 必須為有效格式

    Example: 無效的 email 格式應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | email          |
        | not-an-email   |
      Then 操作失敗
      And 錯誤訊息應為 "invalid email address"

    Example: 空字串 email 應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | email |
        |       |
      Then 操作失敗
      And 錯誤訊息應為 "invalid email address"

  # ==========================================================
  # 驗證：timezone
  # ==========================================================

  Rule: 前置（驗證）- timezone 必須為有效時區字串

    Example: 無效的時區應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | timezone       |
        | Invalid/Zone   |
      Then 操作失敗
      And 錯誤訊息應為 "invalid timezone"

  # ==========================================================
  # 驗證：start_of_week
  # ==========================================================

  Rule: 前置（驗證）- start_of_week 必須介於 0 到 6

    Example: start_of_week 為 7 應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | start_of_week |
        | 7             |
      Then 操作失敗
      And 錯誤訊息應為 "start_of_week must be between 0 and 6"

    Example: start_of_week 為負數應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | start_of_week |
        | -1            |
      Then 操作失敗
      And 錯誤訊息應為 "start_of_week must be between 0 and 6"

  # ==========================================================
  # 驗證：show_on_front
  # ==========================================================

  Rule: 前置（驗證）- show_on_front 僅接受 posts 或 page

    Example: 無效的 show_on_front 值應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | show_on_front |
        | invalid       |
      Then 操作失敗
      And 錯誤訊息應為 "show_on_front must be posts or page"

  # ==========================================================
  # 驗證：default_ping_status / default_comment_status
  # ==========================================================

  Rule: 前置（驗證）- 預設留言與 Pingback 狀態僅接受 open 或 closed

    Example: 無效的 default_comment_status 應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | default_comment_status |
        | maybe                  |
      Then 操作失敗
      And 錯誤訊息應為 "default_comment_status must be open or closed"

    Example: 無效的 default_ping_status 應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新網站設定：
        | default_ping_status |
        | maybe               |
      Then 操作失敗
      And 錯誤訊息應為 "default_ping_status must be open or closed"

  # ==========================================================
  # 回應結構
  # ==========================================================

  Rule: 後置（回應）- 更新後回傳完整設定物件

    Example: 更新單一欄位後回傳包含所有欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | title     | description | timezone    |
        | My Site   | A blog      | Asia/Taipei |
      When 用戶 "Admin" 更新網站設定：
        | title      |
        | New Title  |
      Then 操作成功
      And 設定 "title" 應為 "New Title"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "email"
      And 查詢結果應包含欄位 "timezone"
      And 查詢結果應包含欄位 "date_format"
      And 查詢結果應包含欄位 "time_format"
      And 查詢結果應包含欄位 "start_of_week"
      And 查詢結果應包含欄位 "language"
      And 查詢結果應包含欄位 "use_smilies"
      And 查詢結果應包含欄位 "default_category"
      And 查詢結果應包含欄位 "default_post_format"
      And 查詢結果應包含欄位 "posts_per_page"
      And 查詢結果應包含欄位 "show_on_front"
      And 查詢結果應包含欄位 "page_on_front"
      And 查詢結果應包含欄位 "page_for_posts"
      And 查詢結果應包含欄位 "default_ping_status"
      And 查詢結果應包含欄位 "default_comment_status"
      And 查詢結果應包含欄位 "site_logo"
      And 查詢結果應包含欄位 "site_icon"
