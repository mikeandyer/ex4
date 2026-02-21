Feature: 字型家族列表
  作為投稿者以上角色的用戶
  我想要查詢所有字型家族
  以便了解系統中可用的字型資源

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-families-controller.php

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢字型家族列表
      When 未認證用戶查詢字型家族列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_posts 能力（Contributor+）

    Example: Subscriber 無法查詢字型家族列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢字型家族列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 可查詢字型家族列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name       | slug       | fontFamily              |
        | FF-001 | Open Sans  | open-sans  | 'Open Sans', sans-serif |
      When 用戶 "Dave" 查詢字型家族列表
      Then 操作成功

    Example: Author 可查詢字型家族列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢字型家族列表
      Then 操作成功

    Example: Editor 可查詢字型家族列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢字型家族列表
      Then 操作成功

    Example: Administrator 可查詢字型家族列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢字型家族列表
      Then 操作成功

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回所有字型家族

    Example: 查詢字型家族列表返回所有字型家族
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name       | slug       | fontFamily              |
        | FF-001 | Open Sans  | open-sans  | 'Open Sans', sans-serif |
        | FF-002 | Roboto     | roboto     | 'Roboto', sans-serif    |
        | FF-003 | Lato       | lato       | 'Lato', sans-serif      |
      When 用戶 "Dave" 查詢字型家族列表
      Then 操作成功
      And 查詢結果應包含 3 個字型家族

    Example: 無字型家族時返回空列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢字型家族列表
      Then 操作成功
      And 查詢結果應包含 0 個字型家族

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含字型家族完整資訊

    Example: 字型家族列表包含完整欄位
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              | preview                     | theme_json_version |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif | https://example.com/preview | 3                  |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Dave" 查詢字型家族列表
      Then 操作成功
      And 第 1 個字型家族應包含欄位 "id"
      And 第 1 個字型家族應包含欄位 "theme_json_version" 為 3
      And 第 1 個字型家族應包含欄位 "font_faces"
      And 第 1 個字型家族的 font_family_settings 應包含 "name" 為 "Open Sans"
      And 第 1 個字型家族的 font_family_settings 應包含 "slug" 為 "open-sans"
      And 第 1 個字型家族的 font_family_settings 應包含 "fontFamily"
      And 第 1 個字型家族的 font_family_settings 應包含 "preview"

  # ==========================================================
  # 分頁
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有 15 個字型家族
      When 用戶 "Dave" 查詢字型家族列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個字型家族
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有 15 個字型家族
      When 用戶 "Dave" 查詢字型家族列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 個字型家族

  # ==========================================================
  # 排序
  # ==========================================================

  Rule: 後置（排序）- 支援依 id 和 include 排序

    Example: 依 id 升序排列
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
        | FF-002 | Roboto    | roboto    | 'Roboto', sans-serif    |
        | FF-003 | Lato      | lato      | 'Lato', sans-serif      |
      When 用戶 "Dave" 查詢字型家族列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 個字型家族的 font_family_settings 應包含 "name" 為 "Open Sans"
      And 第 3 個字型家族的 font_family_settings 應包含 "name" 為 "Lato"

    Example: 依 include 順序排列
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
        | FF-002 | Roboto    | roboto    | 'Roboto', sans-serif    |
        | FF-003 | Lato      | lato      | 'Lato', sans-serif      |
      When 用戶 "Dave" 查詢字型家族列表，include 為 ["FF-003", "FF-001"]，排序為 "include"
      Then 操作成功
      And 查詢結果應包含 2 個字型家族
      And 第 1 個字型家族的 font_family_settings 應包含 "name" 為 "Lato"
      And 第 2 個字型家族的 font_family_settings 應包含 "name" 為 "Open Sans"
