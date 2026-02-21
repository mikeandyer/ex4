Feature: 刪除小工具
  作為系統管理員
  我想要刪除小工具
  以便移除不再需要的小工具或將其停用

  # 參考: https://developer.wordpress.org/rest-api/reference/widgets/#delete-a-widget

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除小工具
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 未認證用戶刪除小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可刪除小工具

    Example: Subscriber 無法刪除小工具
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Frank" 刪除小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法刪除小工具
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Charlie" 刪除小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除小工具
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Alice" 刪除小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除小工具
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Dave" 刪除小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 小工具必須存在

    Example: 刪除不存在的小工具回傳 404
      When 用戶 "Admin" 刪除小工具 "text-999"
      Then 操作失敗
      And 錯誤訊息應為 "widget not found"

  # ==========================================================
  # 停用小工具（預設行為，force=false）
  # ==========================================================

  Rule: 後置（停用）- 預設刪除將小工具移至 wp_inactive_widgets

    Example: 刪除小工具預設移至停用區
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 刪除小工具 "text-2"
      Then 操作成功
      And 小工具 "text-2" 的 sidebar 應為 "wp_inactive_widgets"

    Example: 刪除後回傳小工具資訊
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 刪除小工具 "text-2"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "text-2"
      And 查詢結果應包含欄位 "sidebar" 為 "wp_inactive_widgets"

    Example: force=false 時將小工具移至停用區
      Given 系統中有以下小工具：
        | id       | id_base | sidebar   |
        | search-3 | search  | sidebar-1 |
      When 用戶 "Admin" 刪除小工具 "search-3"，force 為 false
      Then 操作成功
      And 小工具 "search-3" 的 sidebar 應為 "wp_inactive_widgets"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除小工具

    Example: 永久刪除小工具
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 永久刪除小工具 "text-2"
      Then 操作成功
      And 系統中應不存在小工具 "text-2"

    Example: 永久刪除停用區的小工具
      Given 系統中有以下小工具：
        | id     | id_base | sidebar             |
        | text-2 | text    | wp_inactive_widgets |
      When 用戶 "Admin" 永久刪除小工具 "text-2"
      Then 操作成功
      And 系統中應不存在小工具 "text-2"

    Example: 永久刪除回傳被刪除的小工具資訊
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 永久刪除小工具 "text-2"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "text-2"
      And 查詢結果應包含欄位 "deleted" 為 true

  # ==========================================================
  # 永久刪除不存在的小工具
  # ==========================================================

  Rule: 前置（存在性）- 永久刪除時小工具必須存在

    Example: 永久刪除不存在的小工具回傳 404
      When 用戶 "Admin" 永久刪除小工具 "text-999"
      Then 操作失敗
      And 錯誤訊息應為 "widget not found"
