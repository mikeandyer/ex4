
Feature: 取得選單項目
  作為 Administrator
  我想要透過 ID 取得單一選單項目
  以便查看選單項目的詳細資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-items/#retrieve-a-nav-menu-item

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法取得選單項目
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 未認證用戶查詢選單項目 "ITEM-01"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法取得選單項目
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Charlie" 查詢選單項目 "ITEM-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得選單項目
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Alice" 查詢選單項目 "ITEM-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得選單項目
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Dave" 查詢選單項目 "ITEM-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法取得選單項目
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Bob" 查詢選單項目 "ITEM-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 選單項目必須存在

    Example: 查詢不存在的選單項目回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢選單項目 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可透過 ID 取得選單項目

    Example: Administrator 成功取得選單項目
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | object | object_id | status  | menu_order | target | attr_title |
        | ITEM-01 | 首頁   | https://example.com | custom | custom | 0         | publish | 1          | _blank | 首頁連結   |
      When 用戶 "Admin" 查詢選單項目 "ITEM-01"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "ITEM-01"
      And 查詢結果應包含欄位 "title" rendered 為 "首頁"
      And 查詢結果應包含欄位 "url" 為 "https://example.com"
      And 查詢結果應包含欄位 "type" 為 "custom"
      And 查詢結果應包含欄位 "status" 為 "publish"
      And 查詢結果應包含欄位 "menu_order" 為 1
      And 查詢結果應包含欄位 "target" 為 "_blank"
      And 查詢結果應包含欄位 "menus" 為 "MENU-01"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: view context 回傳標準欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 查詢選單項目 "ITEM-01"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "type"
      And 查詢結果應包含欄位 "menus"

    Example: edit context 回傳含 raw 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 查詢選單項目 "ITEM-01"，context 為 "edit"
      Then 操作成功
      And 查詢結果中 title 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 查詢選單項目 "ITEM-01"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "type"
