Feature: 更新小工具
  作為系統管理員
  我想要更新小工具的設定或移動到不同的側邊欄
  以便調整網站上小工具的內容與位置

  # 參考: https://developer.wordpress.org/rest-api/reference/widgets/#update-a-widget

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新小工具
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 未認證用戶更新小工具 "text-2"，sidebar 為 "sidebar-2"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可更新小工具

    Example: Subscriber 無法更新小工具
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Frank" 更新小工具 "text-2"，sidebar 為 "sidebar-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法更新小工具
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Charlie" 更新小工具 "text-2"，sidebar 為 "sidebar-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新小工具
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Alice" 更新小工具 "text-2"，sidebar 為 "sidebar-2"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 小工具必須存在

    Example: 更新不存在的小工具回傳 404
      When 用戶 "Admin" 更新小工具 "text-999"，sidebar 為 "sidebar-2"
      Then 操作失敗
      And 錯誤訊息應為 "widget not found"

  # ==========================================================
  # 移動小工具到不同側邊欄
  # ==========================================================

  Rule: 後置（移動）- 可移動小工具到不同側邊欄

    Example: 將小工具從 sidebar-1 移動到 sidebar-2
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 更新小工具 "text-2"：
        | sidebar   |
        | sidebar-2 |
      Then 操作成功
      And 小工具 "text-2" 的 sidebar 應為 "sidebar-2"

    Example: 將小工具移至停用區
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 更新小工具 "text-2"：
        | sidebar             |
        | wp_inactive_widgets |
      Then 操作成功
      And 小工具 "text-2" 的 sidebar 應為 "wp_inactive_widgets"

  # ==========================================================
  # 更新 Instance 設定
  # ==========================================================

  Rule: 後置（instance）- 可更新小工具的 instance 設定

    Example: 更新文字小工具的標題
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   | instance_title |
        | text-2 | text    | sidebar-1 | Old Title      |
      When 用戶 "Admin" 更新小工具 "text-2"：
        | instance_title | instance_text    |
        | New Title      | Updated content  |
      Then 操作成功
      And 小工具 "text-2" 的 rendered 不為空

    Example: 更新搜尋小工具的標題
      Given 系統中有以下小工具：
        | id       | id_base | sidebar   | instance_title |
        | search-3 | search  | sidebar-1 | Old Search     |
      When 用戶 "Admin" 更新小工具 "search-3"：
        | instance_title |
        | New Search     |
      Then 操作成功
      And 小工具 "search-3" 的 rendered 不為空

  # ==========================================================
  # 同時移動並更新
  # ==========================================================

  Rule: 後置（複合更新）- 可同時移動並更新小工具設定

    Example: 同時移動小工具並更新設定
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   | instance_title |
        | text-2 | text    | sidebar-1 | Old Title      |
      When 用戶 "Admin" 更新小工具 "text-2"：
        | sidebar   | instance_title | instance_text         |
        | sidebar-2 | New Title      | Moved and updated     |
      Then 操作成功
      And 小工具 "text-2" 的 sidebar 應為 "sidebar-2"
      And 小工具 "text-2" 的 rendered 不為空

  # ==========================================================
  # 回傳渲染結果
  # ==========================================================

  Rule: 後置（渲染）- 更新後回傳新的渲染結果

    Example: 更新小工具後回傳更新後的渲染 HTML
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   | instance_title |
        | text-2 | text    | sidebar-1 | Old Title      |
      When 用戶 "Admin" 更新小工具 "text-2"：
        | instance_title | instance_text    |
        | Updated Title  | Updated text     |
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空
      And 查詢結果應包含欄位 "id" 為 "text-2"
