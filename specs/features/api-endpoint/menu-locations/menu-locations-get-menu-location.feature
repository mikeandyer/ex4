Feature: 取得選單位置
  作為 Administrator
  我想要取得特定的選單位置資訊
  以便查看該位置的詳細設定與指派的選單

  # 參考: https://developer.wordpress.org/rest-api/reference/menu-locations/#retrieve-a-menu-location

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法取得選單位置
      Given 系統中有以下選單位置：
        | name    | description  | menu |
        | primary | Primary Menu | 10   |
      When 未認證用戶取得選單位置 "primary"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得選單位置
      Given 用戶 "Alice" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下選單位置：
        | name    | description  | menu |
        | primary | Primary Menu | 10   |
      When 用戶 "Alice" 取得選單位置 "primary"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得選單位置
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下選單位置：
        | name    | description  | menu |
        | primary | Primary Menu | 10   |
      When 用戶 "Bob" 取得選單位置 "primary"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得選單位置
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      And 系統中有以下選單位置：
        | name    | description  | menu |
        | primary | Primary Menu | 10   |
      When 用戶 "Charlie" 取得選單位置 "primary"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得選單位置
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下選單位置：
        | name    | description  | menu |
        | primary | Primary Menu | 10   |
      When 用戶 "Dave" 取得選單位置 "primary"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # Administrator 取得
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可取得選單位置詳細資訊

    Example: Administrator 成功取得選單位置
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下選單位置：
        | name    | description  | menu |
        | primary | Primary Menu | 10   |
      When 用戶 "Admin" 取得選單位置 "primary"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "primary"
      And 查詢結果應包含欄位 "description" 為 "Primary Menu"
      And 查詢結果應包含欄位 "menu" 為 10

    Example: 取得未指派選單的位置
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下選單位置：
        | name    | description  | menu |
        | sidebar | Sidebar Menu | 0    |
      When 用戶 "Admin" 取得選單位置 "sidebar"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "sidebar"
      And 查詢結果應包含欄位 "menu" 為 0

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 選單位置必須存在

    Example: 取得不存在的選單位置回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得選單位置 "nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "menu location not found"
