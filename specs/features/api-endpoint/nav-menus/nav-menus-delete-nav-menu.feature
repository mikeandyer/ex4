
Feature: 刪除導覽選單
  作為 Administrator
  我想要刪除導覽選單
  以便移除不需要的導覽選單

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menus/#delete-a-nav-menu

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除導覽選單
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 未認證用戶刪除導覽選單 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法刪除導覽選單
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Charlie" 刪除導覽選單 "MENU-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除導覽選單
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Alice" 刪除導覽選單 "MENU-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除導覽選單
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Dave" 刪除導覽選單 "MENU-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除導覽選單
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Bob" 刪除導覽選單 "MENU-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 導覽選單必須存在

    Example: 刪除不存在的導覽選單回傳 404
      When 用戶 "Admin" 刪除導覽選單 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  # ==========================================================
  # force=true 必要性
  # ==========================================================

  Rule: 前置（force）- 刪除導覽選單必須帶 force=true

    Example: 未帶 force=true 無法刪除導覽選單
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 刪除導覽選單 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "menus do not support trashing"

    Example: force=false 無法刪除導覽選單
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 刪除導覽選單 "MENU-01"，force 為 false
      Then 操作失敗
      And 錯誤訊息應為 "menus do not support trashing"

  # ==========================================================
  # 永久刪除
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除導覽選單

    Example: 永久刪除導覽選單
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 刪除導覽選單 "MENU-01"，force 為 true
      Then 操作成功
      And 系統中應不存在導覽選單 "MENU-01"

    Example: 刪除後回傳被刪除的導覽選單資訊
      Given 系統中有以下導覽選單：
        | id      | name     | slug      | description  |
        | MENU-01 | 主選單   | main-menu | 網站主選單   |
      When 用戶 "Admin" 刪除導覽選單 "MENU-01"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true
      And 查詢結果應包含欄位 "previous" 不為空

  # ==========================================================
  # 刪除選單同時清除關聯
  # ==========================================================

  Rule: 後置（清除關聯）- 刪除選單時移除所屬選單項目的關聯

    Example: 刪除導覽選單後其選單項目失去選單歸屬
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                  |
        | ITEM-01 | 首頁     | https://example.com  |
        | ITEM-02 | 關於我們 | https://example.com/about |
      When 用戶 "Admin" 刪除導覽選單 "MENU-01"，force 為 true
      Then 操作成功
      And 系統中應不存在導覽選單 "MENU-01"
