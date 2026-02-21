Feature: 取得全域樣式
  作為 Administrator
  我想要取得全域樣式設定
  以便查看網站的佈景主題樣式與設定

  # 參考: https://developer.wordpress.org/rest-api/reference/global-styles/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法取得全域樣式
      Given 系統中有全域樣式，ID 為 "GS-001"
      When 未認證用戶取得全域樣式 "GS-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得全域樣式
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Eve" 取得全域樣式 "GS-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得全域樣式
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Dave" 取得全域樣式 "GS-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得全域樣式
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Alice" 取得全域樣式 "GS-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得全域樣式
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Charlie" 取得全域樣式 "GS-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # Administrator 取得全域樣式
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可取得完整全域樣式

    Example: Administrator 成功取得全域樣式
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title                |
        | GS-001 | Custom Styles        |
      When 用戶 "Admin" 取得全域樣式 "GS-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "styles"
      And 查詢結果應包含欄位 "settings"
      And 查詢結果應包含欄位 "title"

    Example: 全域樣式包含 styles 物件
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 的 styles 包含：
        | color_background | color_text | typography_fontSize |
        | #ffffff          | #000000    | 16px                |
      When 用戶 "Admin" 取得全域樣式 "GS-001"
      Then 操作成功
      And 查詢結果的 styles 不為空

    Example: 全域樣式包含 settings 物件
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 的 settings 包含：
        | color_custom | color_link | typography_customFontSize |
        | true         | true       | true                      |
      When 用戶 "Admin" 取得全域樣式 "GS-001"
      Then 操作成功
      And 查詢結果的 settings 不為空

  # ==========================================================
  # 不存在的資源
  # ==========================================================

  Rule: 前置（存在性）- 全域樣式必須存在

    Example: 取得不存在的全域樣式回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得全域樣式 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: edit context 包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      When 用戶 "Admin" 取得全域樣式 "GS-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "styles"
      And 查詢結果應包含欄位 "settings"
      And 查詢結果應包含欄位 "title"

    Example: view context 包含基本欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      When 用戶 "Admin" 取得全域樣式 "GS-001"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "styles"
      And 查詢結果應包含欄位 "settings"
      And 查詢結果應包含欄位 "title"
