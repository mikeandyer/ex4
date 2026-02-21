Feature: 選單位置列表
  作為 Administrator
  我想要查詢所有已註冊的選單位置
  以便瞭解佈景主題支援的選單區域及其指派狀態

  # 參考: https://developer.wordpress.org/rest-api/reference/menu-locations/#list-menu-locations

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法查詢選單位置列表
      When 未認證用戶查詢選單位置列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢選單位置列表
      Given 用戶 "Alice" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Alice" 查詢選單位置列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢選單位置列表
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 查詢選單位置列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢選單位置列表
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      When 用戶 "Charlie" 查詢選單位置列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢選單位置列表
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 查詢選單位置列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # Administrator 查詢
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可查詢完整選單位置列表

    Example: Administrator 成功查詢選單位置列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下選單位置：
        | name    | description      | menu |
        | primary | Primary Menu     | 10   |
        | footer  | Footer Menu      | 20   |
        | sidebar | Sidebar Menu     | 0    |
      When 用戶 "Admin" 查詢選單位置列表
      Then 操作成功
      And 查詢結果應包含 3 個選單位置

    Example: 查詢結果包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下選單位置：
        | name    | description  | menu |
        | primary | Primary Menu | 10   |
      When 用戶 "Admin" 查詢選單位置列表
      Then 操作成功
      And 查詢結果中第 1 個選單位置應包含欄位 "name" 為 "primary"
      And 查詢結果中第 1 個選單位置應包含欄位 "description" 為 "Primary Menu"
      And 查詢結果中第 1 個選單位置應包含欄位 "menu" 為 10

  # ==========================================================
  # 未指派選單
  # ==========================================================

  Rule: 後置（未指派）- 未指派選單的位置 menu 為 0

    Example: 未指派選單的位置回傳 menu 為 0
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下選單位置：
        | name    | description  | menu |
        | primary | Primary Menu | 0    |
      When 用戶 "Admin" 查詢選單位置列表
      Then 操作成功
      And 查詢結果中第 1 個選單位置應包含欄位 "menu" 為 0

  # ==========================================================
  # 無選單位置
  # ==========================================================

  Rule: 後置（空列表）- 無選單位置時回傳空列表

    Example: 佈景主題未註冊選單位置時回傳空列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中沒有已註冊的選單位置
      When 用戶 "Admin" 查詢選單位置列表
      Then 操作成功
      And 查詢結果應包含 0 個選單位置
