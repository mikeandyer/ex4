Feature: 佈景主題列表
  作為用戶
  我想要查詢所有已安裝的佈景主題
  以便了解系統中可用的佈景主題

  # 參考: https://developer.wordpress.org/rest-api/reference/themes/#list-themes

  # ==========================================================
  # 認證需求
  # ==========================================================

  Rule: 前置（認證）- 佈景主題列表需認證

    Example: 未認證用戶無法查詢佈景主題列表
      When 未認證用戶查詢佈景主題列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 已認證用戶預設返回啟用中的佈景主題

    Example: Editor 查詢佈景主題列表，僅返回啟用中的佈景主題
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet        | name              | status   | is_block_theme | version |
        | twentytwentyfive  | Twenty Twenty-Five| active   | true           | 1.0     |
        | twentytwentyfour  | Twenty Twenty-Four| inactive | true           | 1.2     |
        | twentytwentythree | Twenty Twenty-Three| inactive | false          | 1.3     |
      When 用戶 "Alice" 查詢佈景主題列表
      Then 操作成功
      And 查詢結果應包含 1 個佈景主題
      And 第 1 個佈景主題的 stylesheet 應為 "twentytwentyfive"

    Example: Author 查詢佈景主題列表，僅返回啟用中的佈景主題
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status   | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active   | true           |
        | twentytwentyfour | Twenty Twenty-Four| inactive | true           |
      When 用戶 "Bob" 查詢佈景主題列表
      Then 操作成功
      And 查詢結果應包含 1 個佈景主題

    Example: Subscriber 查詢佈景主題列表，僅返回啟用中的佈景主題
      Given 用戶 "Carol" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status   | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active   | true           |
        | twentytwentyfour | Twenty Twenty-Four| inactive | true           |
      When 用戶 "Carol" 查詢佈景主題列表
      Then 操作成功
      And 查詢結果應包含 1 個佈景主題

  # ==========================================================
  # 依狀態篩選 (status)
  # ==========================================================

  Rule: 後置（篩選）- 支援依狀態篩選佈景主題

    Example: 篩選 active 佈景主題
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet       | name              | status   | is_block_theme |
        | twentytwentyfive | Twenty Twenty-Five| active   | true           |
        | twentytwentyfour | Twenty Twenty-Four| inactive | true           |
      When 用戶 "Alice" 查詢佈景主題列表，status 為 "active"
      Then 操作成功
      And 查詢結果應包含 1 個佈景主題
      And 第 1 個佈景主題的 stylesheet 應為 "twentytwentyfive"
      And 第 1 個佈景主題的 status 應為 "active"

  # ----------------------------------------------------------

  Rule: 前置（權限）- inactive 佈景主題需要 switch_themes 能力

    Example: Administrator 可篩選 inactive 佈景主題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下佈景主題：
        | stylesheet        | name               | status   | is_block_theme |
        | twentytwentyfive  | Twenty Twenty-Five | active   | true           |
        | twentytwentyfour  | Twenty Twenty-Four | inactive | true           |
        | twentytwentythree | Twenty Twenty-Three| inactive | false          |
      When 用戶 "Admin" 查詢佈景主題列表，status 為 "inactive"
      Then 操作成功
      And 查詢結果應包含 2 個佈景主題

    Example: Editor 無法篩選 inactive 佈景主題
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      When 用戶 "Alice" 查詢佈景主題列表，status 為 "inactive"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法篩選 inactive 佈景主題
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      When 用戶 "Bob" 查詢佈景主題列表，status 為 "inactive"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法篩選 inactive 佈景主題
      Given 用戶 "Carol" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Carol" 查詢佈景主題列表，status 為 "inactive"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法篩選 inactive 佈景主題
      Given 用戶 "Dave" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Dave" 查詢佈景主題列表，status 為 "inactive"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # Administrator 查看所有佈景主題
  # ==========================================================

  Rule: 後置（管理員）- Administrator 可查看所有佈景主題

    Example: Administrator 不篩選狀態時，返回所有佈景主題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下佈景主題：
        | stylesheet        | name               | status   | is_block_theme | version |
        | twentytwentyfive  | Twenty Twenty-Five | active   | true           | 1.0     |
        | twentytwentyfour  | Twenty Twenty-Four | inactive | true           | 1.2     |
        | twentytwentythree | Twenty Twenty-Three| inactive | false          | 1.3     |
      When 用戶 "Admin" 查詢佈景主題列表
      Then 操作成功
      And 查詢結果應包含 3 個佈景主題

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含佈景主題完整資訊

    Example: 佈景主題列表包含完整欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下佈景主題：
        | stylesheet       | template         | name              | status | is_block_theme | version | requires_wp | requires_php |
        | twentytwentyfive | twentytwentyfive | Twenty Twenty-Five| active | true           | 1.0     | 6.7         | 7.2          |
      When 用戶 "Alice" 查詢佈景主題列表
      Then 操作成功
      And 第 1 個佈景主題應包含欄位 "stylesheet" 為 "twentytwentyfive"
      And 第 1 個佈景主題應包含欄位 "template" 為 "twentytwentyfive"
      And 第 1 個佈景主題應包含欄位 "status" 為 "active"
      And 第 1 個佈景主題應包含欄位 "is_block_theme" 為 true
      And 第 1 個佈景主題應包含欄位 "version" 為 "1.0"
      And 第 1 個佈景主題應包含欄位 "requires_wp" 為 "6.7"
      And 第 1 個佈景主題應包含欄位 "requires_php" 為 "7.2"
      And 第 1 個佈景主題應包含欄位 "screenshot" 不為空
      And 第 1 個佈景主題應包含欄位 "theme_supports"

  # ==========================================================
  # 子佈景主題
  # ==========================================================

  Rule: 後置（子佈景主題）- 子佈景主題的 template 指向父佈景主題

    Example: 子佈景主題列表中 template 不同於 stylesheet
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下佈景主題：
        | stylesheet       | template         | name              | status   | is_block_theme |
        | twentytwentyfive | twentytwentyfive | Twenty Twenty-Five| inactive | true           |
        | my-child-theme   | twentytwentyfive | My Child Theme    | active   | true           |
      When 用戶 "Admin" 查詢佈景主題列表
      Then 操作成功
      And 查詢結果中 stylesheet 為 "my-child-theme" 的佈景主題 template 應為 "twentytwentyfive"

  # ==========================================================
  # 區塊佈景主題
  # ==========================================================

  Rule: 後置（區塊主題）- 正確標示區塊佈景主題

    Example: 區塊佈景主題的 is_block_theme 為 true
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下佈景主題：
        | stylesheet        | name               | status   | is_block_theme |
        | twentytwentyfive  | Twenty Twenty-Five | active   | true           |
        | classic-theme     | Classic Theme      | inactive | false          |
      When 用戶 "Admin" 查詢佈景主題列表
      Then 操作成功
      And 查詢結果中 stylesheet 為 "twentytwentyfive" 的佈景主題 is_block_theme 應為 true
      And 查詢結果中 stylesheet 為 "classic-theme" 的佈景主題 is_block_theme 應為 false
