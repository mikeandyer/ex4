Feature: 小工具類型列表
  作為系統管理員
  我想要查詢已註冊的小工具類型列表
  以便了解系統中可用的小工具種類

  # 參考: https://developer.wordpress.org/rest-api/reference/widget-types/#list-widget-types

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力（Administrator）

    Example: 未認證用戶無法查詢小工具類型列表
      When 未認證用戶查詢小工具類型列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢小工具類型列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢小工具類型列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢小工具類型列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢小工具類型列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢小工具類型列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢小工具類型列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢小工具類型列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢小工具類型列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有已註冊小工具類型

    Example: Administrator 查詢小工具類型列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id              | name           | description                  | is_multi | classname          |
        | calendar        | Calendar       | A calendar of your site's posts | true     | WP_Widget_Calendar |
        | search          | Search         | A search form for your site  | true     | WP_Widget_Search   |
        | text            | Text           | Arbitrary text or HTML       | true     | WP_Widget_Text     |
        | recent-posts    | Recent Posts   | Your site's most recent posts | true     | WP_Widget_Recent_Posts |
      When 用戶 "Admin" 查詢小工具類型列表
      Then 操作成功
      And 查詢結果應包含 4 個小工具類型

    Example: 查詢結果包含小工具類型基本資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id       | name     | description                  | is_multi | classname          |
        | calendar | Calendar | A calendar of your site's posts | true     | WP_Widget_Calendar |
      When 用戶 "Admin" 查詢小工具類型列表
      Then 操作成功
      And 第 1 個小工具類型的 id 應為 "calendar"
      And 第 1 個小工具類型的 name 應為 "Calendar"
      And 第 1 個小工具類型的 description 應為 "A calendar of your site's posts"
      And 第 1 個小工具類型的 is_multi 應為 true
      And 第 1 個小工具類型的 classname 應為 "WP_Widget_Calendar"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 後置（context）- 支援不同 context 回應

    Example: edit context 回傳完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id       | name     | description                     |
        | calendar | Calendar | A calendar of your site's posts |
      When 用戶 "Admin" 查詢小工具類型列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個小工具類型應包含欄位 "id"
      And 查詢結果中第 1 個小工具類型應包含欄位 "name"
      And 查詢結果中第 1 個小工具類型應包含欄位 "description"
      And 查詢結果中第 1 個小工具類型應包含欄位 "is_multi"
      And 查詢結果中第 1 個小工具類型應包含欄位 "classname"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id       | name     |
        | calendar | Calendar |
      When 用戶 "Admin" 查詢小工具類型列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 個小工具類型應包含欄位 "id"
      And 查詢結果中第 1 個小工具類型應包含欄位 "name"

  # ==========================================================
  # 唯讀特性
  # ==========================================================

  Rule: 後置（唯讀）- 小工具類型為唯讀資源

    Example: 小工具類型列表為唯讀，不支援建立操作
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id       | name     |
        | calendar | Calendar |
        | search   | Search   |
      When 用戶 "Admin" 查詢小工具類型列表
      Then 操作成功
      And 查詢結果應包含 2 個小工具類型
