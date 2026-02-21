Feature: 查詢單一字型集合
  作為系統管理員
  我想要查詢特定字型集合的詳細資訊
  以便瀏覽集合中可安裝的字型家族與分類

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-collections-controller.php

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢字型集合
      Given 系統中有以下字型集合：
        | slug         | name         | description             |
        | google-fonts | Google Fonts | Google Fonts collection |
      When 未認證用戶查詢字型集合 "google-fonts"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可查詢字型集合（edit_theme_options）

    Example: Subscriber 無法查詢字型集合
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下字型集合：
        | slug         | name         | description             |
        | google-fonts | Google Fonts | Google Fonts collection |
      When 用戶 "Frank" 查詢字型集合 "google-fonts"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢字型集合
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下字型集合：
        | slug         | name         | description             |
        | google-fonts | Google Fonts | Google Fonts collection |
      When 用戶 "Charlie" 查詢字型集合 "google-fonts"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Administrator 可查詢字型集合
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下字型集合：
        | slug         | name         | description             |
        | google-fonts | Google Fonts | Google Fonts collection |
      When 用戶 "Admin" 查詢字型集合 "google-fonts"
      Then 操作成功

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 字型集合必須存在（以 slug 查詢）

    Example: 查詢不存在的字型集合回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢字型集合 "nonexistent-collection"
      Then 操作失敗
      And 錯誤訊息應為 "font collection not found"

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含字型集合完整詳細資訊

    Example: 查詢字型集合返回完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下字型集合：
        | slug         | name         | description             |
        | google-fonts | Google Fonts | Google Fonts collection |
      And 字型集合 "google-fonts" 包含以下字型家族：
        | name      | fontFamily              | slug      | category   |
        | Open Sans | 'Open Sans', sans-serif | open-sans | sans-serif |
        | Roboto    | 'Roboto', sans-serif    | roboto    | sans-serif |
        | Merriweather | 'Merriweather', serif | merriweather | serif   |
      And 字型集合 "google-fonts" 包含以下分類：
        | slug       | name       |
        | sans-serif | Sans Serif |
        | serif      | Serif      |
      When 用戶 "Admin" 查詢字型集合 "google-fonts"
      Then 操作成功
      And 查詢結果應包含欄位 "slug" 為 "google-fonts"
      And 查詢結果應包含欄位 "name" 為 "Google Fonts"
      And 查詢結果應包含欄位 "description" 為 "Google Fonts collection"
      And 查詢結果的 font_families 應包含 3 個字型家族
      And 查詢結果的 categories 應包含 2 個分類

  # ==========================================================
  # Context 參數
  # ==========================================================

  Rule: 後置（context）- 支援 view context

    Example: 使用 view context 查詢字型集合
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下字型集合：
        | slug         | name         | description             |
        | google-fonts | Google Fonts | Google Fonts collection |
      When 用戶 "Admin" 查詢字型集合 "google-fonts"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "font_families"
      And 查詢結果應包含欄位 "categories"

  # ==========================================================
  # 字型家族與分類內容
  # ==========================================================

  Rule: 後置（字型家族內容）- font_families 包含各字型的設定資訊

    Example: 字型集合的 font_families 包含各字型的詳細設定
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下字型集合：
        | slug         | name         | description             |
        | google-fonts | Google Fonts | Google Fonts collection |
      And 字型集合 "google-fonts" 包含以下字型家族：
        | name      | fontFamily              | slug      | category   |
        | Open Sans | 'Open Sans', sans-serif | open-sans | sans-serif |
      And 字型集合 "google-fonts" 包含以下分類：
        | slug         | name         |
        | sans-serif   | Sans Serif   |
        | serif        | Serif        |
        | display      | Display      |
      When 用戶 "Admin" 查詢字型集合 "google-fonts"
      Then 操作成功
      And 查詢結果的第 1 個字型家族應包含 "name" 為 "Open Sans"
      And 查詢結果的第 1 個字型家族應包含 "fontFamily" 為 "'Open Sans', sans-serif"
      And 查詢結果的第 1 個字型家族應包含 "slug" 為 "open-sans"
      And 查詢結果的第 1 個字型家族應包含 "category" 為 "sans-serif"
      And 查詢結果的 categories 應包含 3 個分類
