Feature: 更新側邊欄
  作為系統管理員
  我想要更新側邊欄的小工具配置
  以便重新排列或指派小工具到特定側邊欄

  # 參考: https://developer.wordpress.org/rest-api/reference/sidebars/#update-a-sidebar

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新側邊欄
      Given 系統中有以下側邊欄：
        | id        | name    | status | widgets           |
        | sidebar-1 | Primary | active | ["widget_text-1"] |
      When 未認證用戶更新側邊欄 "sidebar-1"，widgets 為 ["widget_text-1", "widget_search-2"]
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可更新側邊欄

    Example: Editor 無法更新側邊欄
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下側邊欄：
        | id        | name    | status | widgets           |
        | sidebar-1 | Primary | active | ["widget_text-1"] |
      When 用戶 "Charlie" 更新側邊欄 "sidebar-1"，widgets 為 ["widget_text-1", "widget_search-2"]
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新側邊欄
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下側邊欄：
        | id        | name    | status | widgets           |
        | sidebar-1 | Primary | active | ["widget_text-1"] |
      When 用戶 "Alice" 更新側邊欄 "sidebar-1"，widgets 為 ["widget_text-1"]
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新側邊欄
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下側邊欄：
        | id        | name    | status | widgets           |
        | sidebar-1 | Primary | active | ["widget_text-1"] |
      When 用戶 "Frank" 更新側邊欄 "sidebar-1"，widgets 為 ["widget_text-1"]
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 側邊欄必須存在

    Example: 更新不存在的側邊欄回傳 404
      When 用戶 "Admin" 更新側邊欄 "nonexistent-sidebar"，widgets 為 ["widget_text-1"]
      Then 操作失敗
      And 錯誤訊息應為 "sidebar not found"

  # ==========================================================
  # 更新小工具配置
  # ==========================================================

  Rule: 後置（更新小工具）- 可更新側邊欄的小工具陣列

    Example: 新增小工具到側邊欄
      Given 系統中有以下側邊欄：
        | id        | name    | status | widgets           |
        | sidebar-1 | Primary | active | ["widget_text-1"] |
      When 用戶 "Admin" 更新側邊欄 "sidebar-1"，widgets 為 ["widget_text-1", "widget_search-2"]
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "sidebar-1"
      And 查詢結果的 widgets 應包含 2 個小工具

    Example: 重新排序側邊欄的小工具
      Given 系統中有以下側邊欄：
        | id        | name    | status | widgets                                     |
        | sidebar-1 | Primary | active | ["widget_text-1", "widget_search-2", "widget_categories-3"] |
      When 用戶 "Admin" 更新側邊欄 "sidebar-1"，widgets 為 ["widget_categories-3", "widget_text-1", "widget_search-2"]
      Then 操作成功
      And 查詢結果的 widgets 應包含 3 個小工具

    Example: 移除所有小工具
      Given 系統中有以下側邊欄：
        | id        | name    | status | widgets                          |
        | sidebar-1 | Primary | active | ["widget_text-1", "widget_search-2"] |
      When 用戶 "Admin" 更新側邊欄 "sidebar-1"，widgets 為 []
      Then 操作成功
      And 查詢結果的 widgets 應包含 0 個小工具

  # ==========================================================
  # 回傳欄位
  # ==========================================================

  Rule: 後置（回傳）- 更新成功後回傳完整側邊欄資訊

    Example: 更新後回傳更新後的側邊欄資訊
      Given 系統中有以下側邊欄：
        | id        | name    | description  | status | widgets           |
        | sidebar-1 | Primary | Main sidebar | active | ["widget_text-1"] |
      When 用戶 "Admin" 更新側邊欄 "sidebar-1"，widgets 為 ["widget_text-1", "widget_search-2"]
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "sidebar-1"
      And 查詢結果應包含欄位 "name" 為 "Primary"
      And 查詢結果應包含欄位 "description" 為 "Main sidebar"
      And 查詢結果應包含欄位 "status" 為 "active"
      And 查詢結果應包含欄位 "widgets"

  # ==========================================================
  # 更新不影響其他側邊欄
  # ==========================================================

  Rule: 後置（隔離）- 更新一個側邊欄不影響其他側邊欄

    Example: 更新側邊欄不影響其他側邊欄
      Given 系統中有以下側邊欄：
        | id        | name    | status | widgets           |
        | sidebar-1 | Primary | active | ["widget_text-1"] |
        | sidebar-2 | Footer  | active | ["widget_search-2"] |
      When 用戶 "Admin" 更新側邊欄 "sidebar-1"，widgets 為 ["widget_text-1", "widget_categories-3"]
      Then 操作成功
      When 用戶 "Admin" 查詢側邊欄 "sidebar-2"
      Then 操作成功
      And 查詢結果的 widgets 應包含 1 個小工具
