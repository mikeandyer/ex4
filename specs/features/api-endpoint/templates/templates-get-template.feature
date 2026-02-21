Feature: 取得範本
  作為系統管理員
  我想要透過識別碼取得單一範本
  以便查看範本的詳細內容與配置

  # 參考: https://developer.wordpress.org/rest-api/reference/templates/#retrieve-a-template

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法取得範本
      Given 系統中有以下範本：
        | id                      | slug  | theme            |
        | twentytwentyfive//index | index | twentytwentyfive |
      When 未認證用戶查詢範本 "twentytwentyfive//index"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得範本
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下範本：
        | id                      | slug  | theme            |
        | twentytwentyfive//index | index | twentytwentyfive |
      When 用戶 "Frank" 查詢範本 "twentytwentyfive//index"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得範本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下範本：
        | id                      | slug  | theme            |
        | twentytwentyfive//index | index | twentytwentyfive |
      When 用戶 "Charlie" 查詢範本 "twentytwentyfive//index"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得範本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下範本：
        | id                      | slug  | theme            |
        | twentytwentyfive//index | index | twentytwentyfive |
      When 用戶 "Alice" 查詢範本 "twentytwentyfive//index"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可透過識別碼取得範本

    Example: 取得範本的完整資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | theme            | type        | source | origin | title | description   | status  | wp_id | has_theme_file | is_custom |
        | twentytwentyfive//index | index | twentytwentyfive | wp_template | theme  | theme  | Index | Main template | publish | 101   | true           | false     |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "twentytwentyfive//index"
      And 查詢結果應包含欄位 "slug" 為 "index"
      And 查詢結果應包含欄位 "theme" 為 "twentytwentyfive"
      And 查詢結果應包含欄位 "type" 為 "wp_template"
      And 查詢結果應包含欄位 "source" 為 "theme"
      And 查詢結果應包含欄位 "status" 為 "publish"
      And 查詢結果應包含欄位 "has_theme_file" 為 true
      And 查詢結果應包含欄位 "is_custom" 為 false

    Example: 取得自訂範本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                            | slug       | theme            | source | is_custom | has_theme_file |
        | twentytwentyfive//custom-page | custom-page | twentytwentyfive | custom | true      | false          |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//custom-page"
      Then 操作成功
      And 查詢結果應包含欄位 "source" 為 "custom"
      And 查詢結果應包含欄位 "is_custom" 為 true
      And 查詢結果應包含欄位 "has_theme_file" 為 false

  # ==========================================================
  # 不存在的範本
  # ==========================================================

  Rule: 前置（存在性）- 範本必須存在

    Example: 查詢不存在的範本回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- 支援 view、edit、embed context

    Example: view context 回傳 rendered 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | content              |
        | twentytwentyfive//index | index | Index | <!-- wp:template-part --> |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 不為空
      And 查詢結果應包含欄位 "content" rendered 不為空

    Example: edit context 回傳含 raw 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | content              |
        | twentytwentyfive//index | index | Index | <!-- wp:template-part --> |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index"，context 為 "edit"
      Then 操作成功
      And 查詢結果中 title 應包含 raw 欄位
      And 查詢結果中 content 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title |
        | twentytwentyfive//index | index | Index |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "theme"
      And 查詢結果應包含欄位 "type"
