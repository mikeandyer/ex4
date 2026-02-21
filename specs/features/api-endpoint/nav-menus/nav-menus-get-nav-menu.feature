
Feature: 取得導覽選單
  作為 Administrator
  我想要透過 ID 取得單一導覽選單
  以便查看導覽選單的詳細資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menus/#retrieve-a-nav-menu

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法取得導覽選單
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 未認證用戶查詢導覽選單 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法取得導覽選單
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Charlie" 查詢導覽選單 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得導覽選單
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Alice" 查詢導覽選單 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得導覽選單
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Dave" 查詢導覽選單 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法取得導覽選單
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Bob" 查詢導覽選單 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 導覽選單必須存在

    Example: 查詢不存在的導覽選單回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢導覽選單 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可透過 ID 取得導覽選單

    Example: Administrator 成功取得導覽選單
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      | description  | auto_add |
        | MENU-01 | 主選單   | main-menu | 網站主選單   | false    |
      And 導覽選單 "MENU-01" 的 locations 為 ["primary"]
      When 用戶 "Admin" 查詢導覽選單 "MENU-01"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "MENU-01"
      And 查詢結果應包含欄位 "name" 為 "主選單"
      And 查詢結果應包含欄位 "slug" 為 "main-menu"
      And 查詢結果應包含欄位 "description" 為 "網站主選單"
      And 查詢結果應包含欄位 "auto_add" 為 false
      And 查詢結果應包含欄位 "locations" 不為空
      And 查詢結果應包含欄位 "meta"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: view context 回傳標準欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      | description  |
        | MENU-01 | 主選單   | main-menu | 網站主選單   |
      When 用戶 "Admin" 查詢導覽選單 "MENU-01"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "meta"
      And 查詢結果應包含欄位 "locations"
      And 查詢結果應包含欄位 "auto_add"

    Example: edit context 回傳完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 查詢導覽選單 "MENU-01"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 查詢導覽選單 "MENU-01"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
