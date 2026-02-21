
Feature: 建立導航
  作為 Editor 以上角色的用戶
  我想要建立一個新的導航選單
  以便為網站建立自訂導航結構

  # 參考: https://developer.wordpress.org/rest-api/reference/navigations/#create-a-navigation

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立導航
      When 未認證用戶建立導航，標題為 "Main Nav"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需具備 edit_theme_options 能力（Editor 以上）

    Example: Subscriber 無法建立導航
      Given 用戶 "Alice" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Alice" 建立導航，標題為 "Main Nav"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立導航
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 建立導航，標題為 "Main Nav"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立導航
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      When 用戶 "Charlie" 建立導航，標題為 "Main Nav"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- 標題為必填

    Example: 未提供標題無法建立導航
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 建立導航但未提供標題
      Then 操作失敗
      And 錯誤訊息應為 "title is required"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設狀態為 draft，type 為 wp_navigation

    Example: 不指定狀態時導航預設為 draft
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 建立導航，標題為 "Main Nav"
      Then 操作成功
      And 導航的狀態應為 "DRAFT"
      And 導航的 type 應為 "wp_navigation"

  # ==========================================================
  # Slug 自動生成
  # ==========================================================

  Rule: 後置（slug）- 自動生成 slug

    Example: 建立導航時自動產生 slug
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 建立導航，標題為 "Main Navigation"
      Then 操作成功
      And 導航的 slug 不為空

    Example: slug 重複時自動加數字後綴
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中已有導航，slug 為 "main-navigation"
      When 用戶 "Dave" 建立導航，標題為 "Main Navigation"
      Then 操作成功
      And 導航的 slug 應為 "main-navigation-2"

    Example: 可自訂 slug
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 建立導航，標題為 "Main Nav"，slug 為 "custom-nav-slug"
      Then 操作成功
      And 導航的 slug 應為 "custom-nav-slug"

  # ==========================================================
  # 狀態設定
  # ==========================================================

  Rule: 後置（狀態）- Editor 可直接發布導航

    Example: Editor 建立導航並直接發布
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 建立導航，標題為 "Published Nav"，狀態為 "publish"
      Then 操作成功
      And 導航的狀態應為 "PUBLISH"
      And 導航的 date 不為空

    Example: Administrator 建立 private 導航
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 建立導航，標題為 "Private Nav"，狀態為 "private"
      Then 操作成功
      And 導航的狀態應為 "PRIVATE"

  # ==========================================================
  # 內容設定
  # ==========================================================

  Rule: 後置（內容）- 可設定導航內容

    Example: 建立包含導航連結區塊的導航
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 建立導航：
        | title       | content                                                    | status  |
        | Header Nav  | <!-- wp:navigation-link {"label":"Home","url":"/"} /-->    | publish |
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Header Nav"
      And 查詢結果應包含欄位 "content" rendered 不為空

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回傳建立的導航完整資訊

    Example: 建立導航回傳完整欄位
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 建立導航：
        | title    | content                                                 | status  |
        | Full Nav | <!-- wp:navigation-link {"label":"About","url":"/about"} /--> | draft   |
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "title" rendered 為 "Full Nav"
      And 查詢結果應包含欄位 "status" 為 "draft"
      And 查詢結果應包含欄位 "type" 為 "wp_navigation"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "date"
