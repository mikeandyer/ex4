Feature: 取得小工具
  作為系統管理員
  我想要透過 ID 取得單一小工具
  以便查看小工具的詳細設定與渲染結果

  # 參考: https://developer.wordpress.org/rest-api/reference/widgets/#retrieve-a-widget

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力（Administrator）

    Example: 未認證用戶無法取得小工具
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 未認證用戶取得小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得小工具
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Frank" 取得小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得小工具
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Charlie" 取得小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得小工具
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Alice" 取得小工具 "text-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得小工具

    Example: Administrator 取得文字小工具
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   | rendered               |
        | text-2 | text    | sidebar-1 | <div>Hello World</div> |
      When 用戶 "Admin" 取得小工具 "text-2"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "text-2"
      And 查詢結果應包含欄位 "id_base" 為 "text"
      And 查詢結果應包含欄位 "sidebar" 為 "sidebar-1"
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: Administrator 取得搜尋小工具
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id       | id_base | sidebar   | rendered                 |
        | search-3 | search  | sidebar-1 | <form>Search form</form> |
      When 用戶 "Admin" 取得小工具 "search-3"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "search-3"
      And 查詢結果應包含欄位 "id_base" 為 "search"

  # ==========================================================
  # 不存在的小工具
  # ==========================================================

  Rule: 前置（存在性）- 小工具不存在回傳 404

    Example: 查詢不存在的小工具
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得小工具 "text-999"
      Then 操作失敗
      And 錯誤訊息應為 "widget not found"

  # ==========================================================
  # Instance 設定
  # ==========================================================

  Rule: 後置（instance）- 回應包含小工具的 instance 設定

    Example: 取得小工具時回傳 instance 設定
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   | instance_title |
        | text-2 | text    | sidebar-1 | My Text Widget |
      When 用戶 "Admin" 取得小工具 "text-2"
      Then 操作成功
      And 查詢結果應包含欄位 "instance"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- 支援不同 context 回應

    Example: edit context 回傳完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 取得小工具 "text-2"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "id_base"
      And 查詢結果應包含欄位 "sidebar"
      And 查詢結果應包含欄位 "rendered"
      And 查詢結果應包含欄位 "instance"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 取得小工具 "text-2"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "id_base"
      And 查詢結果應包含欄位 "sidebar"
