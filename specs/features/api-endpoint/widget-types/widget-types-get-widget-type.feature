Feature: 取得小工具類型
  作為系統管理員
  我想要透過 ID 取得單一小工具類型
  以便查看小工具類型的詳細資訊與表單 HTML

  # 參考: https://developer.wordpress.org/rest-api/reference/widget-types/#retrieve-a-widget-type

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力（Administrator）

    Example: 未認證用戶無法取得小工具類型
      Given 系統中有以下小工具類型：
        | id       | name     |
        | calendar | Calendar |
      When 未認證用戶取得小工具類型 "calendar"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得小工具類型
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下小工具類型：
        | id       | name     |
        | calendar | Calendar |
      When 用戶 "Frank" 取得小工具類型 "calendar"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得小工具類型
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下小工具類型：
        | id       | name     |
        | calendar | Calendar |
      When 用戶 "Charlie" 取得小工具類型 "calendar"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得小工具類型
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下小工具類型：
        | id       | name     |
        | calendar | Calendar |
      When 用戶 "Alice" 取得小工具類型 "calendar"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得小工具類型

    Example: Administrator 取得 calendar 小工具類型
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id       | name     | description                     | is_multi | classname          |
        | calendar | Calendar | A calendar of your site's posts | true     | WP_Widget_Calendar |
      When 用戶 "Admin" 取得小工具類型 "calendar"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "calendar"
      And 查詢結果應包含欄位 "name" 為 "Calendar"
      And 查詢結果應包含欄位 "description" 為 "A calendar of your site's posts"
      And 查詢結果應包含欄位 "is_multi" 為 true
      And 查詢結果應包含欄位 "classname" 為 "WP_Widget_Calendar"

    Example: Administrator 取得 search 小工具類型
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id     | name   | description                 | is_multi |
        | search | Search | A search form for your site | true     |
      When 用戶 "Admin" 取得小工具類型 "search"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "search"
      And 查詢結果應包含欄位 "name" 為 "Search"

    Example: Administrator 取得 text 小工具類型
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id   | name | description              | is_multi |
        | text | Text | Arbitrary text or HTML   | true     |
      When 用戶 "Admin" 取得小工具類型 "text"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "text"
      And 查詢結果應包含欄位 "name" 為 "Text"

  # ==========================================================
  # 不存在的小工具類型
  # ==========================================================

  Rule: 前置（存在性）- 小工具類型不存在回傳 404

    Example: 查詢不存在的小工具類型
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得小工具類型 "nonexistent-widget"
      Then 操作失敗
      And 錯誤訊息應為 "widget type not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- 支援不同 context 回應

    Example: edit context 回傳完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id       | name     |
        | calendar | Calendar |
      When 用戶 "Admin" 取得小工具類型 "calendar"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "is_multi"
      And 查詢結果應包含欄位 "classname"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下小工具類型：
        | id       | name     |
        | calendar | Calendar |
      When 用戶 "Admin" 取得小工具類型 "calendar"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
