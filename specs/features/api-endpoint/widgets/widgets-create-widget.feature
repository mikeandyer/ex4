Feature: 建立小工具
  作為系統管理員
  我想要建立新的小工具並部署到指定的側邊欄
  以便在網站上添加新的功能性元件

  # 參考: https://developer.wordpress.org/rest-api/reference/widgets/#create-a-widget

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立小工具
      When 未認證用戶建立小工具，id_base 為 "text"，sidebar 為 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可建立小工具

    Example: Subscriber 無法建立小工具
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 建立小工具，id_base 為 "text"，sidebar 為 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法建立小工具
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立小工具，id_base 為 "text"，sidebar 為 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立小工具
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立小工具，id_base 為 "text"，sidebar 為 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立小工具
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立小工具，id_base 為 "text"，sidebar 為 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- id_base 和 sidebar 為必填

    Example: 未提供 id_base 無法建立小工具
      When 用戶 "Admin" 建立小工具但未提供 id_base，sidebar 為 "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "id_base is required"

    Example: 未提供 sidebar 無法建立小工具
      When 用戶 "Admin" 建立小工具，id_base 為 "text" 但未提供 sidebar
      Then 操作失敗
      And 錯誤訊息應為 "sidebar is required"

  # ==========================================================
  # 建立不同類型的小工具
  # ==========================================================

  Rule: 後置（建立）- 可建立不同類型的小工具

    Example: 建立文字小工具
      When 用戶 "Admin" 建立小工具：
        | id_base | sidebar   | instance_title | instance_text       |
        | text    | sidebar-1 | Welcome        | Welcome to my site  |
      Then 操作成功
      And 小工具的 id_base 應為 "text"
      And 小工具的 sidebar 應為 "sidebar-1"
      And 小工具的 rendered 不為空

    Example: 建立日曆小工具
      When 用戶 "Admin" 建立小工具，id_base 為 "calendar"，sidebar 為 "sidebar-1"
      Then 操作成功
      And 小工具的 id_base 應為 "calendar"
      And 小工具的 sidebar 應為 "sidebar-1"

    Example: 建立搜尋小工具
      When 用戶 "Admin" 建立小工具：
        | id_base | sidebar   | instance_title  |
        | search  | sidebar-1 | Search Articles |
      Then 操作成功
      And 小工具的 id_base 應為 "search"

  # ==========================================================
  # Instance 設定
  # ==========================================================

  Rule: 後置（instance）- 可透過 instance 傳遞小工具設定

    Example: 建立小工具並設定 instance
      When 用戶 "Admin" 建立小工具：
        | id_base | sidebar   | instance_title | instance_text                 |
        | text    | sidebar-1 | About Us       | We are a software company.    |
      Then 操作成功
      And 小工具的 instance 應包含設定資訊

    Example: 建立小工具不提供 instance
      When 用戶 "Admin" 建立小工具，id_base 為 "calendar"，sidebar 為 "sidebar-2"
      Then 操作成功
      And 小工具的 id_base 應為 "calendar"
      And 小工具的 sidebar 應為 "sidebar-2"

  # ==========================================================
  # 自動產生 ID
  # ==========================================================

  Rule: 後置（ID 生成）- 系統自動產生小工具 ID

    Example: 建立小工具時自動產生唯一 ID
      When 用戶 "Admin" 建立小工具，id_base 為 "text"，sidebar 為 "sidebar-1"
      Then 操作成功
      And 小工具的 id 不為空
      And 小工具的 id 應以 "text-" 開頭

    Example: 多次建立同類型小工具 ID 不重複
      Given 系統中有以下小工具：
        | id     | id_base | sidebar   |
        | text-2 | text    | sidebar-1 |
      When 用戶 "Admin" 建立小工具，id_base 為 "text"，sidebar 為 "sidebar-1"
      Then 操作成功
      And 小工具的 id 應為 "text-3"

  # ==========================================================
  # 回傳渲染結果
  # ==========================================================

  Rule: 後置（渲染）- 建立小工具後回傳渲染結果

    Example: 建立小工具後回傳含渲染 HTML 的結果
      When 用戶 "Admin" 建立小工具：
        | id_base | sidebar   | instance_title | instance_text |
        | text    | sidebar-1 | My Widget      | Hello World   |
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "sidebar" 為 "sidebar-1"
