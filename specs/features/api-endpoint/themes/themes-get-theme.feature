Feature: 取得佈景主題
  作為用戶
  我想要透過 stylesheet 識別碼取得單一佈景主題詳細資訊
  以便了解該佈景主題的屬性與支援功能

  # 參考: https://developer.wordpress.org/rest-api/reference/themes/#retrieve-a-theme

  # ==========================================================
  # 認證需求
  # ==========================================================

  Rule: 前置（認證）- 取得佈景主題需認證

    Example: 未認證用戶無法查詢佈景主題
      When 未認證用戶查詢佈景主題 "twentytwentyfive"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 基本查詢（啟用中佈景主題）
  # ==========================================================

  Rule: 後置（查詢）- 可透過 stylesheet 取得啟用中佈景主題

    Example: Editor 可查看啟用中的佈景主題
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet       | template         | name              | status | is_block_theme | version | requires_wp | requires_php |
        | twentytwentyfive | twentytwentyfive | Twenty Twenty-Five| active | true           | 1.0     | 6.7         | 7.2          |
      When 用戶 "Alice" 查詢佈景主題 "twentytwentyfive"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet" 為 "twentytwentyfive"
      And 查詢結果應包含欄位 "template" 為 "twentytwentyfive"
      And 查詢結果應包含欄位 "status" 為 "active"
      And 查詢結果應包含欄位 "is_block_theme" 為 true
      And 查詢結果應包含欄位 "version" 為 "1.0"
      And 查詢結果應包含欄位 "requires_wp" 為 "6.7"
      And 查詢結果應包含欄位 "requires_php" 為 "7.2"
      And 查詢結果應包含欄位 "screenshot" 不為空
      And 查詢結果應包含欄位 "theme_supports"

    Example: Author 可查看啟用中的佈景主題
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active | true           |
      When 用戶 "Bob" 查詢佈景主題 "twentytwentyfive"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet" 為 "twentytwentyfive"

    Example: Contributor 可查看啟用中的佈景主題
      Given 用戶 "Carol" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active | true           |
      When 用戶 "Carol" 查詢佈景主題 "twentytwentyfive"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet" 為 "twentytwentyfive"

    Example: Subscriber 可查看啟用中的佈景主題
      Given 用戶 "Dave" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active | true           |
      When 用戶 "Dave" 查詢佈景主題 "twentytwentyfive"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet" 為 "twentytwentyfive"

  # ==========================================================
  # inactive 佈景主題權限
  # ==========================================================

  Rule: 前置（權限）- inactive 佈景主題需要 switch_themes 能力

    Example: Administrator 可查看 inactive 佈景主題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status   | is_block_theme |
        | twentytwentyfour | Twenty Twenty-Four| inactive | true           |
      When 用戶 "Admin" 查詢佈景主題 "twentytwentyfour"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet" 為 "twentytwentyfour"
      And 查詢結果應包含欄位 "status" 為 "inactive"

    Example: Editor 無法查看 inactive 佈景主題
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status   | is_block_theme |
        | twentytwentyfour | Twenty Twenty-Four| inactive | true           |
      When 用戶 "Alice" 查詢佈景主題 "twentytwentyfour"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查看 inactive 佈景主題
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status   | is_block_theme |
        | twentytwentyfour | Twenty Twenty-Four| inactive | true           |
      When 用戶 "Bob" 查詢佈景主題 "twentytwentyfour"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查看 inactive 佈景主題
      Given 用戶 "Dave" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status   | is_block_theme |
        | twentytwentyfour | Twenty Twenty-Four| inactive | true           |
      When 用戶 "Dave" 查詢佈景主題 "twentytwentyfour"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 佈景主題不存在
  # ==========================================================

  Rule: 前置（存在性）- 佈景主題不存在回傳 404

    Example: 查詢不存在的佈景主題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢佈景主題 "nonexistent-theme"
      Then 操作失敗
      And 錯誤訊息應為 "theme not found"

    Example: 查詢空 stylesheet 的佈景主題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢佈景主題 ""
      Then 操作失敗
      And 錯誤訊息應為 "theme not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 包含完整基本欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active | true           |
      When 用戶 "Alice" 查詢佈景主題 "twentytwentyfive"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet"
      And 查詢結果應包含欄位 "template"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "version"
      And 查詢結果應包含欄位 "requires_wp"
      And 查詢結果應包含欄位 "requires_php"
      And 查詢結果應包含欄位 "is_block_theme"
      And 查詢結果應包含欄位 "screenshot"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "theme_supports"
      And 查詢結果應包含欄位 "tags"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active | true           |
      When 用戶 "Alice" 查詢佈景主題 "twentytwentyfive"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet"
      And 查詢結果應包含欄位 "template"
      And 查詢結果應包含欄位 "name"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "author"
      And 查詢結果不應包含欄位 "version"
      And 查詢結果不應包含欄位 "theme_supports"

  # ----------------------------------------------------------

  Rule: 後置（context）- edit context 回傳所有欄位

    Example: edit context 包含所有欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active | true           |
      When 用戶 "Admin" 查詢佈景主題 "twentytwentyfive"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet"
      And 查詢結果應包含欄位 "template"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "version"
      And 查詢結果應包含欄位 "requires_wp"
      And 查詢結果應包含欄位 "requires_php"
      And 查詢結果應包含欄位 "is_block_theme"
      And 查詢結果應包含欄位 "screenshot"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "theme_supports"
      And 查詢結果應包含欄位 "tags"

  # ==========================================================
  # 子佈景主題
  # ==========================================================

  Rule: 後置（子佈景主題）- 子佈景主題的 template 指向父佈景主題

    Example: 查看子佈景主題，template 為父佈景主題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下佈景主題：
        | stylesheet     | template         | name           | status | is_block_theme |
        | my-child-theme | twentytwentyfive | My Child Theme | active | true           |
      When 用戶 "Admin" 查詢佈景主題 "my-child-theme"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet" 為 "my-child-theme"
      And 查詢結果應包含欄位 "template" 為 "twentytwentyfive"

    Example: 非子佈景主題，template 等於 stylesheet
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下佈景主題：
        | stylesheet       | template         | name              | status | is_block_theme |
        | twentytwentyfive | twentytwentyfive | Twenty Twenty-Five| active | true           |
      When 用戶 "Admin" 查詢佈景主題 "twentytwentyfive"
      Then 操作成功
      And 查詢結果應包含欄位 "stylesheet" 為 "twentytwentyfive"
      And 查詢結果應包含欄位 "template" 為 "twentytwentyfive"

  # ==========================================================
  # 佈景主題支援功能
  # ==========================================================

  Rule: 後置（theme_supports）- 回應包含佈景主題支援的功能

    Example: 區塊佈景主題包含相關支援功能
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active | true           |
      When 用戶 "Alice" 查詢佈景主題 "twentytwentyfive"
      Then 操作成功
      And 查詢結果應包含欄位 "theme_supports"
      And 查詢結果應包含欄位 "is_block_theme" 為 true

  # ==========================================================
  # 版本需求
  # ==========================================================

  Rule: 後置（版本需求）- 回應包含版本需求資訊

    Example: 佈景主題包含 WordPress 和 PHP 版本需求
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status | version | requires_wp | requires_php |
        | twentytwentyfive | Twenty Twenty-Five| active | 1.0     | 6.7         | 7.2          |
      When 用戶 "Alice" 查詢佈景主題 "twentytwentyfive"
      Then 操作成功
      And 查詢結果應包含欄位 "version" 為 "1.0"
      And 查詢結果應包含欄位 "requires_wp" 為 "6.7"
      And 查詢結果應包含欄位 "requires_php" 為 "7.2"
