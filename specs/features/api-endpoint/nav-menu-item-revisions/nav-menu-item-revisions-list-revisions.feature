
Feature: 選單項目修訂版本列表
  作為 Administrator
  我想要查詢選單項目的修訂版本列表
  以便追蹤選單項目的歷史變更記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-item-revisions/#list-nav-menu-item-revisions

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢選單項目修訂版本列表
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
      When 未認證用戶查詢選單項目 "ITEM-01" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Administrator 可查詢選單項目修訂版本列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
        | REV-002 | 首頁 v2    | 2026-01-02T10:00:00 |
      When 用戶 "Admin" 查詢選單項目 "ITEM-01" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本

    Example: Editor 無法查詢選單項目修訂版本列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Charlie" 查詢選單項目 "ITEM-01" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢選單項目修訂版本列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Alice" 查詢選單項目 "ITEM-01" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢選單項目修訂版本列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Dave" 查詢選單項目 "ITEM-01" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢選單項目修訂版本列表
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Eve" 查詢選單項目 "ITEM-01" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父選單項目存在性
  # ==========================================================

  Rule: 前置（存在性）- 父選單項目必須存在

    Example: 查詢不存在選單項目的修訂版本列表回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢選單項目 "NONEXIST" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設依日期降序排列

    Example: 修訂版本列表預設依日期降序排列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
        | REV-002 | 首頁 v2    | 2026-01-02T10:00:00 |
        | REV-003 | 首頁 v3    | 2026-01-03T10:00:00 |
      When 用戶 "Admin" 查詢選單項目 "ITEM-01" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 3 筆修訂版本
      And 第 1 筆修訂版本的標題應為 "首頁 v3"
      And 第 2 筆修訂版本的標題應為 "首頁 v2"
      And 第 3 筆修訂版本的標題應為 "首頁 v1"

    Example: 無修訂版本時回傳空列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 查詢選單項目 "ITEM-01" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 0 筆修訂版本

  # ==========================================================
  # 分頁 (page, per_page)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有 15 筆修訂版本
      When 用戶 "Admin" 查詢選單項目 "ITEM-01" 的修訂版本列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: per_page 最大值為 100
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 查詢選單項目 "ITEM-01" 的修訂版本列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"
