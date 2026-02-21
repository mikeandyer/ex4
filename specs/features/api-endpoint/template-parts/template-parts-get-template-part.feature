Feature: 取得模板組件
  作為系統管理員
  我想要透過 ID 取得單一模板組件
  以便查看或編輯模板組件的內容與設定

  # 參考: https://developer.wordpress.org/rest-api/reference/template-parts/#retrieve-a-template-part

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力（Administrator）

    Example: 未認證用戶無法取得模板組件
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 未認證用戶取得模板組件 "flavor-developer//header"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得模板組件
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Frank" 取得模板組件 "flavor-developer//header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得模板組件
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Charlie" 取得模板組件 "flavor-developer//header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得模板組件

    Example: Administrator 取得模板組件
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "flavor-developer//header"
      And 查詢結果應包含欄位 "slug" 為 "header"
      And 查詢結果應包含欄位 "theme" 為 "flavor-developer"
      And 查詢結果應包含欄位 "area" 為 "header"
      And 查詢結果應包含欄位 "type" 為 "wp_template_part"
      And 查詢結果應包含欄位 "status" 為 "publish"

    Example: 取得模板組件回傳完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | source | origin | has_theme_file |
        | flavor-developer//header | header | flavor-developer | header | custom | theme  | true           |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header"
      Then 操作成功
      And 查詢結果應包含欄位 "source"
      And 查詢結果應包含欄位 "origin"
      And 查詢結果應包含欄位 "content"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "has_theme_file"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "modified"

  # ==========================================================
  # 不存在的模板組件
  # ==========================================================

  Rule: 前置（存在性）- 模板組件不存在回傳 404

    Example: 查詢不存在的模板組件
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得模板組件 "flavor-developer//nonexist"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳 rendered 欄位

    Example: view context 回傳標準欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header"，context 為 "view"
      Then 操作成功
      And 查詢結果的 title 應包含 rendered 欄位
      And 查詢結果的 content 應包含 rendered 欄位

  Rule: 後置（context）- edit context 回傳含 raw 欄位

    Example: edit context 包含 raw 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 title 應包含 raw 欄位
      And 查詢結果的 content 應包含 raw 欄位

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "theme"
      And 查詢結果應包含欄位 "area"
      And 查詢結果不應包含欄位 "content"
