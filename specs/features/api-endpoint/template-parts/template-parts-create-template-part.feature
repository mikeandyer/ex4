Feature: 建立模板組件
  作為系統管理員
  我想要建立新的模板組件
  以便自訂網站的 header、footer 或 sidebar 等區域

  # 參考: https://developer.wordpress.org/rest-api/reference/template-parts/#create-a-template-part

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立模板組件
      When 未認證用戶建立模板組件，slug 為 "custom-header"，area 為 "header"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可建立模板組件

    Example: Subscriber 無法建立模板組件
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 建立模板組件，slug 為 "custom-header"，area 為 "header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法建立模板組件
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立模板組件，slug 為 "custom-header"，area 為 "header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立模板組件
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立模板組件，slug 為 "custom-header"，area 為 "header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立模板組件
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立模板組件，slug 為 "custom-header"，area 為 "header"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- slug 和 area 為必填

    Example: 未提供 slug 無法建立模板組件
      When 用戶 "Admin" 建立模板組件但未提供 slug，area 為 "header"
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

    Example: 未提供 area 無法建立模板組件
      When 用戶 "Admin" 建立模板組件，slug 為 "custom-header" 但未提供 area
      Then 操作失敗
      And 錯誤訊息應為 "area is required"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設狀態為 publish，類型為 wp_template_part

    Example: 建立模板組件的預設狀態
      When 用戶 "Admin" 建立模板組件，slug 為 "custom-header"，area 為 "header"
      Then 操作成功
      And 模板組件的狀態應為 "PUBLISH"
      And 模板組件的 type 應為 "wp_template_part"
      And 模板組件的 area 應為 "header"

    Example: 建立模板組件後 author 為自己
      When 用戶 "Admin" 建立模板組件，slug 為 "custom-footer"，area 為 "footer"
      Then 操作成功
      And 模板組件的 author 應為用戶 "Admin" 的 ID

  # ==========================================================
  # 建立不同區域的模板組件
  # ==========================================================

  Rule: 後置（區域）- 可建立不同區域的模板組件

    Example: 建立 header 區域模板組件
      When 用戶 "Admin" 建立模板組件，slug 為 "custom-header"，area 為 "header"
      Then 操作成功
      And 模板組件的 area 應為 "header"

    Example: 建立 footer 區域模板組件
      When 用戶 "Admin" 建立模板組件，slug 為 "custom-footer"，area 為 "footer"
      Then 操作成功
      And 模板組件的 area 應為 "footer"

    Example: 建立 sidebar 區域模板組件
      When 用戶 "Admin" 建立模板組件，slug 為 "custom-sidebar"，area 為 "sidebar"
      Then 操作成功
      And 模板組件的 area 應為 "sidebar"

    Example: 建立 uncategorized 區域模板組件
      When 用戶 "Admin" 建立模板組件，slug 為 "custom-part"，area 為 "uncategorized"
      Then 操作成功
      And 模板組件的 area 應為 "uncategorized"

  # ==========================================================
  # 建立包含內容的模板組件
  # ==========================================================

  Rule: 後置（內容）- 可建立包含完整欄位的模板組件

    Example: 建立模板組件並提供內容
      When 用戶 "Admin" 建立模板組件：
        | slug          | area   | title         | content                                                        | description           |
        | custom-header | header | Custom Header | <!-- wp:paragraph --><p>Header content</p><!-- /wp:paragraph --> | A custom header part |
      Then 操作成功
      And 模板組件的 content raw 應為 "<!-- wp:paragraph --><p>Header content</p><!-- /wp:paragraph -->"
      And 查詢結果應包含欄位 "title" rendered 為 "Custom Header"
      And 查詢結果應包含欄位 "description" 為 "A custom header part"

    Example: 建立模板組件不提供內容
      When 用戶 "Admin" 建立模板組件，slug 為 "empty-part"，area 為 "header"
      Then 操作成功
      And 模板組件的 content raw 應為空

  # ==========================================================
  # 狀態設定
  # ==========================================================

  Rule: 後置（狀態）- 可指定模板組件狀態

    Example: 建立 draft 狀態的模板組件
      When 用戶 "Admin" 建立模板組件，slug 為 "draft-header"，area 為 "header"，狀態為 "draft"
      Then 操作成功
      And 模板組件的狀態應為 "DRAFT"
