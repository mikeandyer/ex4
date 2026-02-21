
Feature: 更新導覽選單
  作為 Administrator
  我想要更新導覽選單的名稱、描述或其他屬性
  以便修正或改善導覽選單

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menus/#update-a-nav-menu

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新導覽選單
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 未認證用戶更新導覽選單 "MENU-01"，名稱為 "新主選單"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法更新導覽選單
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Charlie" 更新導覽選單 "MENU-01"，名稱為 "新主選單"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新導覽選單
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Alice" 更新導覽選單 "MENU-01"，名稱為 "新主選單"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新導覽選單
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Dave" 更新導覽選單 "MENU-01"，名稱為 "新主選單"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新導覽選單
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Bob" 更新導覽選單 "MENU-01"，名稱為 "新主選單"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 導覽選單必須存在

    Example: 更新不存在的導覽選單回傳 404
      When 用戶 "Admin" 更新導覽選單 "NONEXIST"，名稱為 "新選單"
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新導覽選單名稱
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 更新導覽選單 "MENU-01"，名稱為 "新主選單"
      Then 操作成功
      And 導覽選單 "MENU-01" 的名稱應為 "新主選單"

    Example: 更新導覽選單描述
      Given 系統中有以下導覽選單：
        | id      | name     | slug      | description |
        | MENU-01 | 主選單   | main-menu | 舊描述      |
      When 用戶 "Admin" 更新導覽選單 "MENU-01"：
        | description  |
        | 新的選單描述 |
      Then 操作成功
      And 導覽選單 "MENU-01" 的 description 應為 "新的選單描述"

    Example: 更新導覽選單 slug
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 更新導覽選單 "MENU-01"：
        | slug     |
        | new-slug |
      Then 操作成功
      And 導覽選單 "MENU-01" 的 slug 應為 "new-slug"

  # ==========================================================
  # auto_add 更新
  # ==========================================================

  Rule: 後置（auto_add）- 可更新 auto_add 設定

    Example: 啟用 auto_add
      Given 系統中有以下導覽選單：
        | id      | name     | slug      | auto_add |
        | MENU-01 | 主選單   | main-menu | false    |
      When 用戶 "Admin" 更新導覽選單 "MENU-01"，auto_add 為 true
      Then 操作成功
      And 導覽選單 "MENU-01" 的 auto_add 應為 true

    Example: 停用 auto_add
      Given 系統中有以下導覽選單：
        | id      | name     | slug      | auto_add |
        | MENU-01 | 主選單   | main-menu | true     |
      When 用戶 "Admin" 更新導覽選單 "MENU-01"，auto_add 為 false
      Then 操作成功
      And 導覽選單 "MENU-01" 的 auto_add 應為 false

  # ==========================================================
  # locations 更新
  # ==========================================================

  Rule: 後置（locations）- 可更新選單位置

    Example: 更新導覽選單的位置
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 的 locations 為 ["primary"]
      When 用戶 "Admin" 更新導覽選單 "MENU-01"，locations 為 ["primary", "footer"]
      Then 操作成功
      And 導覽選單 "MENU-01" 的 locations 應包含 "primary"
      And 導覽選單 "MENU-01" 的 locations 應包含 "footer"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新導覽選單的 meta
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 更新導覽選單 "MENU-01"，meta 為 {"style": "horizontal"}
      Then 操作成功
      And 導覽選單 "MENU-01" 的 meta 應包含 "style" 為 "horizontal"

  # ==========================================================
  # 多欄位同時更新
  # ==========================================================

  Rule: 後置（完整更新）- 可同時更新多個欄位

    Example: 同時更新名稱、描述和 auto_add
      Given 系統中有以下導覽選單：
        | id      | name     | slug      | description | auto_add |
        | MENU-01 | 主選單   | main-menu | 舊描述      | false    |
      When 用戶 "Admin" 更新導覽選單 "MENU-01"：
        | name       | description  | auto_add |
        | 新主選單   | 新描述       | true     |
      Then 操作成功
      And 導覽選單 "MENU-01" 的名稱應為 "新主選單"
      And 導覽選單 "MENU-01" 的 description 應為 "新描述"
      And 導覽選單 "MENU-01" 的 auto_add 應為 true
