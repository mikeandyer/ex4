Feature: 取得側邊欄
  作為系統管理員
  我想要透過識別碼取得單一側邊欄資訊
  以便查看側邊欄的詳細配置與小工具

  # 參考: https://developer.wordpress.org/rest-api/reference/sidebars/#retrieve-a-sidebar

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法取得側邊欄
      Given 系統中有以下側邊欄：
        | id        | name    | status |
        | sidebar-1 | Primary | active |
      When 未認證用戶查詢側邊欄 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得側邊欄
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下側邊欄：
        | id        | name    | status |
        | sidebar-1 | Primary | active |
      When 用戶 "Frank" 查詢側邊欄 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得側邊欄
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下側邊欄：
        | id        | name    | status |
        | sidebar-1 | Primary | active |
      When 用戶 "Charlie" 查詢側邊欄 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得側邊欄
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下側邊欄：
        | id        | name    | status |
        | sidebar-1 | Primary | active |
      When 用戶 "Alice" 查詢側邊欄 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可透過識別碼取得側邊欄

    Example: 取得已啟用的側邊欄資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id        | name    | description  | status | widgets            |
        | sidebar-1 | Primary | Main sidebar | active | ["widget_text-1"]  |
      When 用戶 "Admin" 查詢側邊欄 "sidebar-1"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "sidebar-1"
      And 查詢結果應包含欄位 "name" 為 "Primary"
      And 查詢結果應包含欄位 "description" 為 "Main sidebar"
      And 查詢結果應包含欄位 "status" 為 "active"
      And 查詢結果應包含欄位 "widgets"

    Example: 取得包含多個小工具的側邊欄
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id        | name    | status | widgets                                    |
        | sidebar-1 | Primary | active | ["widget_text-1", "widget_search-2", "widget_categories-3"] |
      When 用戶 "Admin" 查詢側邊欄 "sidebar-1"
      Then 操作成功
      And 查詢結果的 widgets 應包含 3 個小工具

    Example: 取得無小工具的側邊欄
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id        | name   | status   | widgets |
        | sidebar-2 | Footer | inactive | []      |
      When 用戶 "Admin" 查詢側邊欄 "sidebar-2"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "inactive"
      And 查詢結果的 widgets 應包含 0 個小工具

  # ==========================================================
  # 不存在的側邊欄
  # ==========================================================

  Rule: 前置（存在性）- 側邊欄必須存在

    Example: 查詢不存在的側邊欄回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢側邊欄 "nonexistent-sidebar"
      Then 操作失敗
      And 錯誤訊息應為 "sidebar not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: view context 回傳標準欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id        | name    | status |
        | sidebar-1 | Primary | active |
      When 用戶 "Admin" 查詢側邊欄 "sidebar-1"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "widgets"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id        | name    | status |
        | sidebar-1 | Primary | active |
      When 用戶 "Admin" 查詢側邊欄 "sidebar-1"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
