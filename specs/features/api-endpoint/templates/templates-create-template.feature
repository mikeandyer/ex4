Feature: 建立範本
  作為系統管理員
  我想要建立自訂範本
  以便為網站新增自訂頁面佈局

  # 參考: https://developer.wordpress.org/rest-api/reference/templates/#create-a-template

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立範本
      When 未認證用戶建立範本，slug 為 "custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可建立範本

    Example: Editor 無法建立範本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立範本，slug 為 "custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立範本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立範本，slug 為 "custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立範本
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立範本，slug 為 "custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立範本
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 建立範本，slug 為 "custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（必填）- slug 為必填欄位

    Example: 未提供 slug 無法建立範本
      When 用戶 "Admin" 建立範本但未提供 slug
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

    Example: 空字串 slug 無法建立範本
      When 用戶 "Admin" 建立範本，slug 為 ""
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

  # ==========================================================
  # 基本建立
  # ==========================================================

  Rule: 後置（建立）- 可建立自訂範本

    Example: 建立最簡範本（僅 slug）
      When 用戶 "Admin" 建立範本，slug 為 "custom-page"
      Then 操作成功
      And 查詢結果應包含欄位 "slug" 為 "custom-page"
      And 查詢結果應包含欄位 "status" 為 "publish"
      And 查詢結果應包含欄位 "is_custom" 為 true

    Example: 建立含完整欄位的範本
      When 用戶 "Admin" 建立範本：
        | slug        | title       | content                | description     | status  |
        | custom-page | Custom Page | <!-- wp:paragraph --> | A custom layout | publish |
      Then 操作成功
      And 查詢結果應包含欄位 "slug" 為 "custom-page"
      And 查詢結果應包含欄位 "description" 為 "A custom layout"
      And 查詢結果應包含欄位 "status" 為 "publish"

    Example: 建立 draft 狀態的範本
      When 用戶 "Admin" 建立範本，slug 為 "draft-template"，status 為 "draft"
      Then 操作成功
      And 查詢結果應包含欄位 "slug" 為 "draft-template"
      And 查詢結果應包含欄位 "status" 為 "draft"

  # ==========================================================
  # 回傳欄位
  # ==========================================================

  Rule: 後置（回傳）- 建立成功後回傳完整範本資訊

    Example: 建立後回傳完整範本資訊
      When 用戶 "Admin" 建立範本：
        | slug        | title       | content                | description  |
        | custom-page | Custom Page | <!-- wp:heading -->    | Custom desc  |
      Then 操作成功
      And 查詢結果應包含欄位 "id" 不為空
      And 查詢結果應包含欄位 "slug" 為 "custom-page"
      And 查詢結果應包含欄位 "theme" 不為空
      And 查詢結果應包含欄位 "type" 為 "wp_template"
      And 查詢結果應包含欄位 "source" 為 "custom"
      And 查詢結果應包含欄位 "content" 不為空
      And 查詢結果應包含欄位 "title" 不為空
      And 查詢結果應包含欄位 "description" 為 "Custom desc"
      And 查詢結果應包含欄位 "wp_id" 不為空
      And 查詢結果應包含欄位 "has_theme_file" 為 false
      And 查詢結果應包含欄位 "author" 不為空

  # ==========================================================
  # slug 唯一性
  # ==========================================================

  Rule: 前置（唯一性）- slug 不可與現有範本重複

    Example: slug 已存在時建立失敗
      Given 系統中有以下範本：
        | id                            | slug        | theme            |
        | twentytwentyfive//custom-page | custom-page | twentytwentyfive |
      When 用戶 "Admin" 建立範本，slug 為 "custom-page"
      Then 操作失敗
      And 錯誤訊息應為 "template already exists"

  # ==========================================================
  # 設定內容
  # ==========================================================

  Rule: 後置（內容）- 可設定範本的區塊內容

    Example: 建立包含區塊內容的範本
      When 用戶 "Admin" 建立範本，slug 為 "landing"，content 為 "<!-- wp:cover --><div class=\"wp-block-cover\"><p>Welcome</p></div><!-- /wp:cover -->"
      Then 操作成功
      And 查詢結果應包含欄位 "content" 不為空
