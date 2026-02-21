Feature: 更新模板組件
  作為系統管理員
  我想要更新模板組件的內容、標題或設定
  以便修改網站的 header、footer 或 sidebar 等區域樣式

  # 參考: https://developer.wordpress.org/rest-api/reference/template-parts/#update-a-template-part

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新模板組件
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 未認證用戶更新模板組件 "flavor-developer//header"，標題為 "New Header"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可更新模板組件

    Example: Subscriber 無法更新模板組件
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Frank" 更新模板組件 "flavor-developer//header"，標題為 "New Header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法更新模板組件
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Charlie" 更新模板組件 "flavor-developer//header"，標題為 "New Header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新模板組件
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Alice" 更新模板組件 "flavor-developer//header"，標題為 "New Header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 模板組件必須存在

    Example: 更新不存在的模板組件回傳 404
      When 用戶 "Admin" 更新模板組件 "flavor-developer//nonexist"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新模板組件標題
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | title      |
        | flavor-developer//header | header | flavor-developer | header | Old Header |
      When 用戶 "Admin" 更新模板組件 "flavor-developer//header"，標題為 "New Header"
      Then 操作成功
      And 模板組件的 title rendered 應為 "New Header"

    Example: 更新模板組件內容
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Admin" 更新模板組件 "flavor-developer//header"：
        | content                                                             |
        | <!-- wp:paragraph --><p>Updated header</p><!-- /wp:paragraph -->   |
      Then 操作成功
      And 模板組件的 content raw 應為 "<!-- wp:paragraph --><p>Updated header</p><!-- /wp:paragraph -->"

    Example: 更新模板組件描述
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | description     |
        | flavor-developer//header | header | flavor-developer | header | Old description |
      When 用戶 "Admin" 更新模板組件 "flavor-developer//header"：
        | description       |
        | New description   |
      Then 操作成功
      And 查詢結果應包含欄位 "description" 為 "New description"

  # ==========================================================
  # 區域變更
  # ==========================================================

  Rule: 後置（區域）- 可變更模板組件的區域

    Example: 將模板組件從 header 變更為 footer
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Admin" 更新模板組件 "flavor-developer//header"：
        | area   |
        | footer |
      Then 操作成功
      And 模板組件的 area 應為 "footer"

  # ==========================================================
  # 狀態變更
  # ==========================================================

  Rule: 後置（狀態）- 可變更模板組件狀態

    Example: 將模板組件設為 draft
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      When 用戶 "Admin" 更新模板組件 "flavor-developer//header"：
        | status |
        | draft  |
      Then 操作成功
      And 模板組件的狀態應為 "DRAFT"

    Example: 將 draft 模板組件發布
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status |
        | flavor-developer//header | header | flavor-developer | header | DRAFT  |
      When 用戶 "Admin" 更新模板組件 "flavor-developer//header"：
        | status  |
        | publish |
      Then 操作成功
      And 模板組件的狀態應為 "PUBLISH"

  # ==========================================================
  # modified 自動更新
  # ==========================================================

  Rule: 後置（時間戳）- modified 自動更新

    Example: 更新模板組件後 modified 應改變
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   |
        | flavor-developer//header | header | flavor-developer | header |
      When 用戶 "Admin" 更新模板組件 "flavor-developer//header"，標題為 "Updated Header"
      Then 操作成功
      And 模板組件的 modified 應晚於建立時間
