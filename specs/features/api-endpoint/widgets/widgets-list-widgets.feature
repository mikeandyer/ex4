Feature: 小工具列表
  作為系統管理員
  我想要查詢已部署的小工具列表
  以便管理網站上各側邊欄中的小工具

  # 參考: https://developer.wordpress.org/rest-api/reference/widgets/#list-widgets

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力（Administrator）

    Example: 未認證用戶無法查詢小工具列表
      When 未認證用戶查詢小工具列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢小工具列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢小工具列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢小工具列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢小工具列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢小工具列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢小工具列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢小工具列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢小工具列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有已部署的小工具

    Example: Administrator 查詢小工具列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id       | id_base  | sidebar    | rendered                  |
        | text-2   | text     | sidebar-1  | <div>Hello World</div>    |
        | search-3 | search   | sidebar-1  | <form>Search form</form>  |
        | text-4   | text     | sidebar-2  | <div>Footer text</div>    |
      When 用戶 "Admin" 查詢小工具列表
      Then 操作成功
      And 查詢結果應包含 3 個小工具

    Example: 查詢結果包含小工具基本資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   | rendered               |
        | text-2 | text    | sidebar-1 | <div>Hello World</div> |
      When 用戶 "Admin" 查詢小工具列表
      Then 操作成功
      And 第 1 個小工具的 id 應為 "text-2"
      And 第 1 個小工具的 id_base 應為 "text"
      And 第 1 個小工具的 sidebar 應為 "sidebar-1"
      And 第 1 個小工具的 rendered 不為空

  # ==========================================================
  # 依側邊欄篩選 (sidebar)
  # ==========================================================

  Rule: 後置（篩選）- 支援依側邊欄篩選小工具

    Example: 篩選特定側邊欄的小工具
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id       | id_base | sidebar   |
        | text-2   | text    | sidebar-1 |
        | search-3 | search  | sidebar-1 |
        | text-4   | text    | sidebar-2 |
      When 用戶 "Admin" 查詢小工具列表，篩選側邊欄為 "sidebar-1"
      Then 操作成功
      And 查詢結果應包含 2 個小工具

    Example: 篩選無小工具的側邊欄返回空陣列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 查詢小工具列表，篩選側邊欄為 "sidebar-3"
      Then 操作成功
      And 查詢結果應包含 0 個小工具

    Example: 篩選停用小工具的側邊欄
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar              |
        | text-2 | text    | sidebar-1            |
        | text-5 | text    | wp_inactive_widgets  |
      When 用戶 "Admin" 查詢小工具列表，篩選側邊欄為 "wp_inactive_widgets"
      Then 操作成功
      And 查詢結果應包含 1 個小工具

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 後置（context）- 支援不同 context 回應

    Example: edit context 回傳完整欄位含 instance
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 查詢小工具列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個小工具應包含欄位 "id"
      And 查詢結果中第 1 個小工具應包含欄位 "id_base"
      And 查詢結果中第 1 個小工具應包含欄位 "sidebar"
      And 查詢結果中第 1 個小工具應包含欄位 "rendered"
      And 查詢結果中第 1 個小工具應包含欄位 "instance"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 查詢小工具列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 個小工具應包含欄位 "id"
      And 查詢結果中第 1 個小工具應包含欄位 "id_base"
      And 查詢結果中第 1 個小工具應包含欄位 "sidebar"

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無小工具時返回空陣列

    Example: 無已部署小工具時返回空陣列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中無已部署小工具
      When 用戶 "Admin" 查詢小工具列表
      Then 操作成功
      And 查詢結果應包含 0 個小工具
