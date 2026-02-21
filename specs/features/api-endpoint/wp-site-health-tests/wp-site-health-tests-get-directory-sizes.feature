Feature: 取得目錄大小
  作為系統管理員
  我想要取得網站各目錄的磁碟使用量
  以便監控網站的儲存空間使用狀況

  # 參考: https://developer.wordpress.org/rest-api/reference/wp-site-health-tests/
  # Route: /wp/v2/site-health/directory-sizes

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 view_site_health_checks 能力（Administrator）

    Example: 未認證用戶無法取得目錄大小
      When 未認證用戶取得目錄大小
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得目錄大小
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 取得目錄大小
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得目錄大小
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 取得目錄大小
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得目錄大小
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 取得目錄大小
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得目錄大小
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 取得目錄大小
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # WordPress 目錄大小
  # ==========================================================

  Rule: 後置（WordPress 目錄）- 回傳 WordPress 核心目錄大小

    Example: Administrator 取得 WordPress 目錄大小
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統的目錄大小為：
        | directory       | size      | debug     |
        | wordpress_size  | 52428800  | 50.00 MB  |
        | uploads_size    | 104857600 | 100.00 MB |
        | themes_size     | 10485760  | 10.00 MB  |
        | plugins_size    | 20971520  | 20.00 MB  |
        | database_size   | 5242880   | 5.00 MB   |
        | total_size      | 193986560 | 185.00 MB |
      When 用戶 "Admin" 取得目錄大小
      Then 操作成功
      And 查詢結果應包含欄位 "wordpress_size"
      And 查詢結果的 wordpress_size 應包含 "size" 欄位
      And 查詢結果的 wordpress_size 應包含 "debug" 欄位

  # ==========================================================
  # 完整回應
  # ==========================================================

  Rule: 後置（完整回應）- 單次查詢回傳所有目錄大小

    Example: Administrator 取得所有目錄大小
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得目錄大小
      Then 操作成功
      And 查詢結果應包含欄位 "wordpress_size"
      And 查詢結果應包含欄位 "uploads_size"
      And 查詢結果應包含欄位 "themes_size"
      And 查詢結果應包含欄位 "plugins_size"
      And 查詢結果應包含欄位 "database_size"
      And 查詢結果應包含欄位 "total_size"
