Feature: 側邊欄列表
  作為系統管理員
  我想要查詢所有已註冊的側邊欄（小工具區域）
  以便管理網站上的小工具配置

  # 參考: https://developer.wordpress.org/rest-api/reference/sidebars/#list-sidebars

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法查詢側邊欄列表
      When 未認證用戶查詢側邊欄列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢側邊欄列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢側邊欄列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢側邊欄列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢側邊欄列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢側邊欄列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢側邊欄列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢側邊欄列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢側邊欄列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有已註冊的側邊欄

    Example: Administrator 查詢側邊欄列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id         | name          | description      | status   |
        | sidebar-1  | Primary       | Main sidebar     | active   |
        | sidebar-2  | Footer        | Footer area      | active   |
        | sidebar-3  | Header        | Header widgets   | inactive |
      When 用戶 "Admin" 查詢側邊欄列表
      Then 操作成功
      And 查詢結果應包含 3 個側邊欄

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含側邊欄完整資訊

    Example: 側邊欄列表包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id        | name    | description  | class        | before_widget                  | after_widget | before_title    | after_title    | status | widgets          |
        | sidebar-1 | Primary | Main sidebar | sidebar-main | <div class="widget %2$s">      | </div>       | <h2 class="wt"> | </h2>          | active | ["widget_text-1"] |
      When 用戶 "Admin" 查詢側邊欄列表
      Then 操作成功
      And 第 1 個側邊欄應包含欄位 "id" 為 "sidebar-1"
      And 第 1 個側邊欄應包含欄位 "name" 為 "Primary"
      And 第 1 個側邊欄應包含欄位 "description" 為 "Main sidebar"
      And 第 1 個側邊欄應包含欄位 "class" 不為空
      And 第 1 個側邊欄應包含欄位 "before_widget" 不為空
      And 第 1 個側邊欄應包含欄位 "after_widget" 不為空
      And 第 1 個側邊欄應包含欄位 "before_title" 不為空
      And 第 1 個側邊欄應包含欄位 "after_title" 不為空
      And 第 1 個側邊欄應包含欄位 "status" 為 "active"
      And 第 1 個側邊欄應包含欄位 "widgets"

  # ==========================================================
  # Context
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: edit context 包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id        | name    | status |
        | sidebar-1 | Primary | active |
      When 用戶 "Admin" 查詢側邊欄列表，context 為 "edit"
      Then 操作成功
      And 第 1 個側邊欄應包含欄位 "id"
      And 第 1 個側邊欄應包含欄位 "name"
      And 第 1 個側邊欄應包含欄位 "description"
      And 第 1 個側邊欄應包含欄位 "status"
      And 第 1 個側邊欄應包含欄位 "widgets"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下側邊欄：
        | id        | name    | status |
        | sidebar-1 | Primary | active |
      When 用戶 "Admin" 查詢側邊欄列表，context 為 "embed"
      Then 操作成功
      And 第 1 個側邊欄應包含欄位 "id"
      And 第 1 個側邊欄應包含欄位 "name"

  # ==========================================================
  # 無已註冊側邊欄
  # ==========================================================

  Rule: 後置（空結果）- 無已註冊側邊欄時返回空陣列

    Example: 無已註冊側邊欄
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中無已註冊側邊欄
      When 用戶 "Admin" 查詢側邊欄列表
      Then 操作成功
      And 查詢結果應包含 0 個側邊欄
