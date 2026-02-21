Feature: 模板組件列表
  作為系統管理員
  我想要查詢模板組件列表
  以便瀏覽和管理網站上的所有模板組件（header、footer、sidebar 等）

  # 參考: https://developer.wordpress.org/rest-api/reference/template-parts/#list-template-parts

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力（Administrator）

    Example: 未認證用戶無法查詢模板組件列表
      When 未認證用戶查詢模板組件列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢模板組件列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢模板組件列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢模板組件列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢模板組件列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢模板組件列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢模板組件列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢模板組件列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢模板組件列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有已註冊模板組件

    Example: Administrator 查詢模板組件列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                          | slug   | theme       | area   | status  |
        | flavor-developer//header    | header | flavor-developer | header | PUBLISH |
        | flavor-developer//footer    | footer | flavor-developer | footer | PUBLISH |
        | flavor-developer//sidebar-1 | sidebar-1 | flavor-developer | sidebar | PUBLISH |
      When 用戶 "Admin" 查詢模板組件列表
      Then 操作成功
      And 查詢結果應包含 3 個模板組件

    Example: 查詢結果包含模板組件基本資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  | has_theme_file |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH | true           |
      When 用戶 "Admin" 查詢模板組件列表
      Then 操作成功
      And 第 1 個模板組件的 id 應為 "flavor-developer//header"
      And 第 1 個模板組件的 slug 應為 "header"
      And 第 1 個模板組件的 theme 應為 "flavor-developer"
      And 第 1 個模板組件的 area 應為 "header"
      And 第 1 個模板組件的 type 應為 "wp_template_part"

  # ==========================================================
  # 依區域篩選 (area)
  # ==========================================================

  Rule: 後置（篩選）- 支援依區域篩選模板組件

    Example: 篩選 header 區域模板組件
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                          | slug      | theme       | area   |
        | flavor-developer//header    | header    | flavor-developer | header |
        | flavor-developer//footer    | footer    | flavor-developer | footer |
        | flavor-developer//sidebar-1 | sidebar-1 | flavor-developer | sidebar |
      When 用戶 "Admin" 查詢模板組件列表，篩選區域為 "header"
      Then 操作成功
      And 查詢結果應包含 1 個模板組件
      And 第 1 個模板組件的 area 應為 "header"

    Example: 篩選 footer 區域模板組件
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                          | slug      | theme       | area   |
        | flavor-developer//header    | header    | flavor-developer | header |
        | flavor-developer//footer    | footer    | flavor-developer | footer |
      When 用戶 "Admin" 查詢模板組件列表，篩選區域為 "footer"
      Then 操作成功
      And 查詢結果應包含 1 個模板組件

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 後置（context）- 支援不同 context 回應

    Example: edit context 回傳完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Admin" 查詢模板組件列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個模板組件的 title 應包含 raw 欄位
      And 查詢結果中第 1 個模板組件的 content 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Admin" 查詢模板組件列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 個模板組件應包含欄位 "id"
      And 查詢結果中第 1 個模板組件應包含欄位 "slug"
      And 查詢結果中第 1 個模板組件應包含欄位 "theme"
      And 查詢結果中第 1 個模板組件應包含欄位 "area"

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無模板組件時返回空陣列

    Example: 無模板組件時返回空陣列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中無模板組件
      When 用戶 "Admin" 查詢模板組件列表
      Then 操作成功
      And 查詢結果應包含 0 個模板組件
