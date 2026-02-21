
Feature: 刪除選單項目
  作為 Administrator
  我想要刪除選單項目
  以便移除導覽選單中不需要的項目

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-items/#delete-a-nav-menu-item

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除選單項目
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 未認證用戶刪除選單項目 "ITEM-01"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法刪除選單項目
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Charlie" 刪除選單項目 "ITEM-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除選單項目
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Alice" 刪除選單項目 "ITEM-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除選單項目
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Dave" 刪除選單項目 "ITEM-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除選單項目
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Bob" 刪除選單項目 "ITEM-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 選單項目必須存在

    Example: 刪除不存在的選單項目回傳 404
      When 用戶 "Admin" 刪除選單項目 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  # ==========================================================
  # force=true 必要性
  # ==========================================================

  Rule: 前置（force）- 刪除選單項目必須帶 force=true

    Example: 未帶 force=true 無法刪除選單項目
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 刪除選單項目 "ITEM-01"
      Then 操作失敗
      And 錯誤訊息應為 "menu items do not support trashing"

    Example: force=false 無法刪除選單項目
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 刪除選單項目 "ITEM-01"，force 為 false
      Then 操作失敗
      And 錯誤訊息應為 "menu items do not support trashing"

  # ==========================================================
  # 永久刪除
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除選單項目

    Example: 永久刪除選單項目
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 刪除選單項目 "ITEM-01"，force 為 true
      Then 操作成功
      And 系統中應不存在選單項目 "ITEM-01"

    Example: 刪除後回傳被刪除的選單項目資訊
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 刪除選單項目 "ITEM-01"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true
      And 查詢結果應包含欄位 "previous" 不為空

  # ==========================================================
  # 刪除有子選單項目的父選單項目
  # ==========================================================

  Rule: 後置（階層）- 刪除父選單項目時子項目的 parent 歸零

    Example: 刪除父選單項目後子項目的 parent 變為 0
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                       | type   | status  | menu_order | parent |
        | ITEM-01 | 首頁     | https://example.com       | custom | publish | 1          | 0      |
        | ITEM-02 | 子頁面   | https://example.com/child | custom | publish | 2          | ITEM-01|
      When 用戶 "Admin" 刪除選單項目 "ITEM-01"，force 為 true
      Then 操作成功
      And 系統中應不存在選單項目 "ITEM-01"
      And 選單項目 "ITEM-02" 的 parent 應為 0
