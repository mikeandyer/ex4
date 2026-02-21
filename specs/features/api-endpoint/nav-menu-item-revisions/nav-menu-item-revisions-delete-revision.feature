
Feature: 刪除選單項目修訂版本
  作為 Administrator
  我想要刪除選單項目的修訂版本
  以便清理不需要的歷史記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-item-revisions/#delete-a-nav-menu-item-revision

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除選單項目修訂版本
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
      When 未認證用戶刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Administrator 可刪除選單項目修訂版本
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
      When 用戶 "Admin" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功

    Example: Editor 無法刪除選單項目修訂版本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除選單項目修訂版本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除選單項目修訂版本
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除選單項目修訂版本
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
      When 用戶 "Eve" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 父選單項目與修訂版本必須存在

    Example: 父選單項目不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 刪除選單項目 "NONEXIST" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

    Example: 修訂版本不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 刪除選單項目 "ITEM-01" 的修訂版本 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

    Example: 修訂版本不屬於指定的父選單項目回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                       | type   | status  | menu_order |
        | ITEM-01 | 首頁     | https://example.com       | custom | publish | 1          |
        | ITEM-02 | 關於我們 | https://example.com/about | custom | publish | 2          |
      And 選單項目 "ITEM-02" 有以下修訂版本：
        | id      | title          | date                |
        | REV-001 | 關於我們 v1    | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ==========================================================
  # force=true 必要性
  # ==========================================================

  Rule: 前置（參數）- 必須帶 force=true 參數

    Example: 不帶 force 參數無法刪除修訂版本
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
      When 用戶 "Admin" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

    Example: force=false 時無法刪除修訂版本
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
      When 用戶 "Admin" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 false
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

  # ==========================================================
  # 永久刪除行為
  # ==========================================================

  Rule: 後置（永久刪除）- 修訂版本永久從資料庫中移除

    Example: 刪除修訂版本後從系統中移除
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
      When 用戶 "Admin" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 系統中應不存在修訂版本 "REV-001"
      And 選單項目 "ITEM-01" 的修訂版本數量應為 1

    Example: 刪除修訂版本回傳被刪除的修訂版本資訊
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
      When 用戶 "Admin" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "parent" 為 "ITEM-01"

  # ==========================================================
  # 刪除不影響父選單項目
  # ==========================================================

  Rule: 後置（隔離）- 刪除修訂版本不影響父選單項目

    Example: 刪除修訂版本後父選單項目仍然存在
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
      When 用戶 "Admin" 刪除選單項目 "ITEM-01" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 選單項目 "ITEM-01" 應仍然存在
      And 選單項目 "ITEM-01" 的 status 應為 "publish"
