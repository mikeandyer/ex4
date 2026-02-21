
Feature: 取得選單項目修訂版本
  作為 Administrator
  我想要取得特定的選單項目修訂版本
  以便查看選單項目在某個時間點的內容

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-item-revisions/#retrieve-a-nav-menu-item-revision

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法取得選單項目修訂版本
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | date                |
        | REV-001 | 首頁 v1    | 2026-01-01T10:00:00 |
      When 未認證用戶取得選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Administrator 可取得選單項目修訂版本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 選單項目 "ITEM-01" 有以下修訂版本：
        | id      | title      | url                     | date                |
        | REV-001 | 首頁 v1    | https://example.com/v1  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "title" rendered 為 "首頁 v1"
      And 查詢結果應包含欄位 "parent" 為 "ITEM-01"

    Example: Editor 無法取得選單項目修訂版本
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
      When 用戶 "Charlie" 取得選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得選單項目修訂版本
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
      When 用戶 "Alice" 取得選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得選單項目修訂版本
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
      When 用戶 "Dave" 取得選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法取得選單項目修訂版本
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
      When 用戶 "Eve" 取得選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 父選單項目與修訂版本必須存在

    Example: 父選單項目不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得選單項目 "NONEXIST" 的修訂版本 "REV-001"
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
      When 用戶 "Admin" 取得選單項目 "ITEM-01" 的修訂版本 "NONEXIST"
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
      When 用戶 "Admin" 取得選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ==========================================================
  # 回應欄位完整性
  # ==========================================================

  Rule: 後置（欄位）- 回應包含完整的修訂版本欄位

    Example: 取得修訂版本回傳完整欄位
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
      When 用戶 "Admin" 取得選單項目 "ITEM-01" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "modified"
      And 查詢結果應包含欄位 "modified_gmt"
      And 查詢結果應包含欄位 "parent" 為 "ITEM-01"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "guid"
