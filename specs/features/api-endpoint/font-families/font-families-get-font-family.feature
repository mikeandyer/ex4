Feature: 查詢單一字型家族
  作為已認證的用戶
  我想要查詢特定字型家族的詳細資訊
  以便了解該字型家族的設定與可用字型面

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-families-controller.php

  Background:
    Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 未認證用戶查詢字型家族 "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 read_post 能力

    Example: Subscriber 無法查詢字型家族
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Frank" 查詢字型家族 "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 可查詢字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 查詢字型家族 "FF-001"
      Then 操作成功

    Example: Author 可查詢字型家族
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Alice" 查詢字型家族 "FF-001"
      Then 操作成功

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 字型家族必須存在

    Example: 查詢不存在的字型家族回傳 404
      When 用戶 "Dave" 查詢字型家族 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含字型家族完整詳細資訊

    Example: 查詢字型家族返回完整欄位
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              | preview                     | theme_json_version |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif | https://example.com/preview | 3                  |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
        | FC-002 | Open Sans  | italic    | 400        |
      When 用戶 "Dave" 查詢字型家族 "FF-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "theme_json_version" 為 3
      And 查詢結果應包含欄位 "font_faces"
      And 查詢結果的 font_faces 應包含 2 個字型面
      And 查詢結果的 font_family_settings 應包含 "name" 為 "Open Sans"
      And 查詢結果的 font_family_settings 應包含 "slug" 為 "open-sans"
      And 查詢結果的 font_family_settings 應包含 "fontFamily" 為 "'Open Sans', sans-serif"
      And 查詢結果的 font_family_settings 應包含 "preview" 為 "https://example.com/preview"

  # ==========================================================
  # Context 參數
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: 使用 view context 查詢字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 查詢字型家族 "FF-001"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "theme_json_version"
      And 查詢結果應包含欄位 "font_family_settings"

    Example: 使用 edit context 查詢字型家族
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 查詢字型家族 "FF-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "font_family_settings"

    Example: 使用 embed context 查詢字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 查詢字型家族 "FF-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "font_family_settings"

  # ==========================================================
  # 無字型面
  # ==========================================================

  Rule: 後置（空字型面）- 無字型面時 font_faces 為空陣列

    Example: 字型家族無字型面時返回空 font_faces
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 查詢字型家族 "FF-001"
      Then 操作成功
      And 查詢結果的 font_faces 應包含 0 個字型面
