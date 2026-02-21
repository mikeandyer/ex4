
Feature: 更新選單項目
  作為 Administrator
  我想要更新選單項目的標題、連結或其他屬性
  以便修正或改善導覽選單中的項目

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-items/#update-a-nav-menu-item

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
    And 系統中有以下導覽選單：
      | id      | name     | slug      |
      | MENU-01 | 主選單   | main-menu |
    And 導覽選單 "MENU-01" 包含以下選單項目：
      | id      | title  | url                 | type   | status  | menu_order |
      | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新選單項目
      When 未認證用戶更新選單項目 "ITEM-01"，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法更新選單項目
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 更新選單項目 "ITEM-01"，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新選單項目
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 更新選單項目 "ITEM-01"，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新選單項目
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 更新選單項目 "ITEM-01"，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新選單項目
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 更新選單項目 "ITEM-01"，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 選單項目必須存在

    Example: 更新不存在的選單項目回傳 404
      When 用戶 "Admin" 更新選單項目 "NONEXIST"，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新選單項目標題
      When 用戶 "Admin" 更新選單項目 "ITEM-01"，title 為 "新首頁"
      Then 操作成功
      And 選單項目 "ITEM-01" 的 title rendered 應為 "新首頁"

    Example: 更新選單項目 URL
      When 用戶 "Admin" 更新選單項目 "ITEM-01"：
        | url                         |
        | https://example.com/new-url |
      Then 操作成功
      And 選單項目 "ITEM-01" 的 url 應為 "https://example.com/new-url"

    Example: 更新選單項目狀態
      When 用戶 "Admin" 更新選單項目 "ITEM-01"：
        | status |
        | draft  |
      Then 操作成功
      And 選單項目 "ITEM-01" 的 status 應為 "draft"

  # ==========================================================
  # 排序更新 (menu_order)
  # ==========================================================

  Rule: 後置（排序）- 可更新選單項目排序

    Example: 更新選單項目的 menu_order
      When 用戶 "Admin" 更新選單項目 "ITEM-01"：
        | menu_order |
        | 5          |
      Then 操作成功
      And 選單項目 "ITEM-01" 的 menu_order 應為 5

  # ==========================================================
  # 階層結構 (parent)
  # ==========================================================

  Rule: 後置（階層）- 可變更選單項目的父子關係

    Example: 將選單項目移為子項目
      Given 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                       | type   | status  | menu_order |
        | ITEM-02 | 關於我們 | https://example.com/about | custom | publish | 2          |
      When 用戶 "Admin" 更新選單項目 "ITEM-02"：
        | parent  |
        | ITEM-01 |
      Then 操作成功
      And 選單項目 "ITEM-02" 的 parent 應為 "ITEM-01"

    Example: 將子項目移為頂層項目
      Given 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                       | type   | status  | menu_order | parent  |
        | ITEM-02 | 關於我們 | https://example.com/about | custom | publish | 2          | ITEM-01 |
      When 用戶 "Admin" 更新選單項目 "ITEM-02"：
        | parent |
        | 0      |
      Then 操作成功
      And 選單項目 "ITEM-02" 的 parent 應為 0

  # ==========================================================
  # target 與 classes
  # ==========================================================

  Rule: 後置（target）- 可更新開啟方式

    Example: 更新 target 為 _blank
      When 用戶 "Admin" 更新選單項目 "ITEM-01"：
        | target |
        | _blank |
      Then 操作成功
      And 選單項目 "ITEM-01" 的 target 應為 "_blank"

  Rule: 後置（classes）- 可更新 CSS classes

    Example: 更新選單項目的 CSS classes
      When 用戶 "Admin" 更新選單項目 "ITEM-01"，classes 為 ["active", "primary"]
      Then 操作成功
      And 選單項目 "ITEM-01" 的 classes 應包含 "active"
      And 選單項目 "ITEM-01" 的 classes 應包含 "primary"

  # ==========================================================
  # 多欄位同時更新
  # ==========================================================

  Rule: 後置（完整更新）- 可同時更新多個欄位

    Example: 同時更新標題、URL 和 menu_order
      When 用戶 "Admin" 更新選單項目 "ITEM-01"：
        | title      | url                         | menu_order |
        | 新首頁     | https://example.com/new     | 10         |
      Then 操作成功
      And 選單項目 "ITEM-01" 的 title rendered 應為 "新首頁"
      And 選單項目 "ITEM-01" 的 url 應為 "https://example.com/new"
      And 選單項目 "ITEM-01" 的 menu_order 應為 10
