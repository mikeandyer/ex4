Feature: 取得網站設定
  作為 Administrator
  我想要取得網站的所有設定
  以便查看與管理網站的基本配置

  # 參考: https://developer.wordpress.org/rest-api/reference/settings/#retrieve-a-settings

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 manage_options 能力

    Example: 未認證用戶無法取得設定
      When 未認證用戶取得網站設定
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得設定
      Given 用戶 "Alice" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Alice" 取得網站設定
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得設定
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 取得網站設定
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得設定
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      When 用戶 "Charlie" 取得網站設定
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得設定
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 取得網站設定
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # Administrator 取得設定
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可取得完整網站設定

    Example: Administrator 成功取得所有設定欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | title       | description    | url                    | email             |
        | My WP Site  | Just a blog    | https://example.com    | admin@example.com |
      When 用戶 "Admin" 取得網站設定
      Then 操作成功
      And 查詢結果應包含欄位 "title" 為 "My WP Site"
      And 查詢結果應包含欄位 "description" 為 "Just a blog"
      And 查詢結果應包含欄位 "url" 為 "https://example.com"
      And 查詢結果應包含欄位 "email" 為 "admin@example.com"

    Example: 設定回應包含所有欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | timezone     | date_format | time_format | start_of_week | language |
        | Asia/Taipei  | Y-m-d       | H:i         | 1             | zh_TW    |
      When 用戶 "Admin" 取得網站設定
      Then 操作成功
      And 查詢結果應包含欄位 "timezone" 為 "Asia/Taipei"
      And 查詢結果應包含欄位 "date_format" 為 "Y-m-d"
      And 查詢結果應包含欄位 "time_format" 為 "H:i"
      And 查詢結果應包含欄位 "start_of_week" 為 1
      And 查詢結果應包含欄位 "language" 為 "zh_TW"

    Example: 設定回應包含布林與前端顯示欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | use_smilies | default_category | default_post_format | posts_per_page | show_on_front |
        | true        | 1                | standard            | 10             | posts         |
      When 用戶 "Admin" 取得網站設定
      Then 操作成功
      And 查詢結果應包含欄位 "use_smilies" 為 true
      And 查詢結果應包含欄位 "default_category" 為 1
      And 查詢結果應包含欄位 "default_post_format" 為 "standard"
      And 查詢結果應包含欄位 "posts_per_page" 為 10
      And 查詢結果應包含欄位 "show_on_front" 為 "posts"

    Example: 設定回應包含靜態首頁與留言設定
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | page_on_front | page_for_posts | default_ping_status | default_comment_status |
        | 0             | 0              | open                | open                   |
      When 用戶 "Admin" 取得網站設定
      Then 操作成功
      And 查詢結果應包含欄位 "page_on_front" 為 0
      And 查詢結果應包含欄位 "page_for_posts" 為 0
      And 查詢結果應包含欄位 "default_ping_status" 為 "open"
      And 查詢結果應包含欄位 "default_comment_status" 為 "open"

    Example: 設定回應包含 site_logo 與 site_icon
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的網站設定為：
        | site_logo | site_icon |
        | 42        | 55        |
      When 用戶 "Admin" 取得網站設定
      Then 操作成功
      And 查詢結果應包含欄位 "site_logo" 為 42
      And 查詢結果應包含欄位 "site_icon" 為 55
