Feature: 更新範本
  作為系統管理員
  我想要更新範本的內容與設定
  以便修改網站的頁面佈局

  # 參考: https://developer.wordpress.org/rest-api/reference/templates/#update-a-template

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新範本
      Given 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 未認證用戶更新範本 "twentytwentyfive//index"，title 為 "Updated Index"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可更新範本

    Example: Editor 無法更新範本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Charlie" 更新範本 "twentytwentyfive//index"，title 為 "Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新範本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Alice" 更新範本 "twentytwentyfive//index"，title 為 "Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新範本
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Frank" 更新範本 "twentytwentyfive//index"，title 為 "Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 範本必須存在

    Example: 更新不存在的範本回傳 404
      When 用戶 "Admin" 更新範本 "twentytwentyfive//nonexistent"，title 為 "Updated"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ==========================================================
  # 更新內容
  # ==========================================================

  Rule: 後置（更新內容）- 可更新範本的 content

    Example: 更新範本內容
      Given 系統中有以下範本：
        | id                      | slug  | title | content              |
        | twentytwentyfive//index | index | Index | <!-- wp:heading --> |
      When 用戶 "Admin" 更新範本 "twentytwentyfive//index"，content 為 "<!-- wp:paragraph --><p>New content</p><!-- /wp:paragraph -->"
      Then 操作成功
      And 查詢結果應包含欄位 "content" 不為空

  # ==========================================================
  # 更新標題
  # ==========================================================

  Rule: 後置（更新標題）- 可更新範本的 title

    Example: 更新範本標題
      Given 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Admin" 更新範本 "twentytwentyfive//index"，title 為 "Updated Index"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Updated Index"

  # ==========================================================
  # 更新描述
  # ==========================================================

  Rule: 後置（更新描述）- 可更新範本的 description

    Example: 更新範本描述
      Given 系統中有以下範本：
        | id                      | slug  | title | description  |
        | twentytwentyfive//index | index | Index | Old desc     |
      When 用戶 "Admin" 更新範本 "twentytwentyfive//index"，description 為 "New description"
      Then 操作成功
      And 查詢結果應包含欄位 "description" 為 "New description"

  # ==========================================================
  # 更新狀態
  # ==========================================================

  Rule: 後置（更新狀態）- 可更新範本的 status

    Example: 將範本設為 draft
      Given 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Admin" 更新範本 "twentytwentyfive//index"，status 為 "draft"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "draft"

    Example: 將 draft 範本發布
      Given 系統中有以下範本：
        | id                            | slug        | title       | status |
        | twentytwentyfive//custom-page | custom-page | Custom Page | draft  |
      When 用戶 "Admin" 更新範本 "twentytwentyfive//custom-page"，status 為 "publish"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "publish"

  # ==========================================================
  # 回傳欄位
  # ==========================================================

  Rule: 後置（回傳）- 更新成功後回傳完整範本資訊

    Example: 更新後回傳完整資訊
      Given 系統中有以下範本：
        | id                      | slug  | title | theme            | status  |
        | twentytwentyfive//index | index | Index | twentytwentyfive | publish |
      When 用戶 "Admin" 更新範本 "twentytwentyfive//index"，title 為 "Updated Index"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "twentytwentyfive//index"
      And 查詢結果應包含欄位 "slug" 為 "index"
      And 查詢結果應包含欄位 "theme" 為 "twentytwentyfive"
      And 查詢結果應包含欄位 "type" 為 "wp_template"
      And 查詢結果應包含欄位 "modified" 不為空
