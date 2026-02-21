Feature: 字型集合列表
  作為系統管理員
  我想要查詢所有已註冊的字型集合
  以便瀏覽可安裝的字型資源庫

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-collections-controller.php

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢字型集合列表
      When 未認證用戶查詢字型集合列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可查詢字型集合列表（edit_theme_options）

    Example: Subscriber 無法查詢字型集合列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢字型集合列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢字型集合列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢字型集合列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢字型集合列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢字型集合列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢字型集合列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢字型集合列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Administrator 可查詢字型集合列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢字型集合列表
      Then 操作成功

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有已註冊的字型集合

    Example: 查詢字型集合列表返回所有已註冊的集合
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下字型集合：
        | slug              | name              | description              |
        | google-fonts      | Google Fonts      | Google Fonts collection  |
        | adobe-fonts       | Adobe Fonts       | Adobe Fonts collection   |
      When 用戶 "Admin" 查詢字型集合列表
      Then 操作成功
      And 查詢結果應包含 2 個字型集合

    Example: 無已註冊字型集合時返回空列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中沒有已註冊的字型集合
      When 用戶 "Admin" 查詢字型集合列表
      Then 操作成功
      And 查詢結果應包含 0 個字型集合

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含字型集合完整資訊

    Example: 字型集合列表包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下字型集合：
        | slug         | name         | description             |
        | google-fonts | Google Fonts | Google Fonts collection |
      And 字型集合 "google-fonts" 包含以下字型家族：
        | name      | fontFamily              | slug      | category   |
        | Open Sans | 'Open Sans', sans-serif | open-sans | sans-serif |
        | Roboto    | 'Roboto', sans-serif    | roboto    | sans-serif |
      And 字型集合 "google-fonts" 包含以下分類：
        | slug       | name       |
        | sans-serif | Sans Serif |
        | serif      | Serif      |
      When 用戶 "Admin" 查詢字型集合列表
      Then 操作成功
      And 第 1 個字型集合應包含欄位 "slug" 為 "google-fonts"
      And 第 1 個字型集合應包含欄位 "name" 為 "Google Fonts"
      And 第 1 個字型集合應包含欄位 "description" 為 "Google Fonts collection"
      And 第 1 個字型集合應包含欄位 "font_families"
      And 第 1 個字型集合應包含欄位 "categories"

  # ==========================================================
  # 分頁
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有 8 個字型集合
      When 用戶 "Admin" 查詢字型集合列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個字型集合
      And 查詢結果的 total 應為 8
      And 查詢結果的 total_pages 應為 2

    Example: 查詢第二頁
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有 8 個字型集合
      When 用戶 "Admin" 查詢字型集合列表，page 為 2，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 3 個字型集合

  # ==========================================================
  # 唯讀端點
  # ==========================================================

  Rule: 前置（唯讀）- 字型集合為唯讀端點，不支援建立、更新、刪除

    Example: 字型集合列表為唯讀，無法透過 API 新增集合
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 嘗試建立字型集合
      Then 操作失敗
      And 錯誤訊息應為 "method not allowed"
