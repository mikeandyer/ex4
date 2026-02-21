Feature: 查詢單一字型面
  作為已認證的用戶
  我想要查詢特定字型面的詳細資訊
  以便了解該字型面的樣式設定與來源檔案

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-faces-controller.php

  Background:
    Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 未認證用戶查詢字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 read_post 能力

    Example: Subscriber 無法查詢字型面
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Frank" 查詢字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 可查詢字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作成功

  # ==========================================================
  # 父資源存在性
  # ==========================================================

  Rule: 前置（父資源）- 父字型家族必須存在

    Example: 父字型家族不存在時回傳 404
      When 用戶 "Dave" 查詢字型家族 "NONEXIST" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 字型面必須存在

    Example: 查詢不存在的字型面回傳 404
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  # ==========================================================
  # 父子歸屬
  # ==========================================================

  Rule: 前置（歸屬）- 字型面必須屬於指定的父字型家族

    Example: 字型面不屬於指定父字型家族時回傳錯誤
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
        | FF-002 | Roboto    | roboto    | 'Roboto', sans-serif    |
      And 字型家族 "FF-002" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Roboto     | normal    | 400        |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含字型面完整詳細資訊

    Example: 查詢字型面返回完整欄位
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight | fontDisplay | fontStretch | unicodeRange | src                              |
        | FC-001 | Open Sans  | normal    | 400        | swap        | normal      | U+0-FF       | https://example.com/os-400.woff2 |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "theme_json_version"
      And 查詢結果的 font_face_settings 應包含 "fontFamily" 為 "Open Sans"
      And 查詢結果的 font_face_settings 應包含 "fontStyle" 為 "normal"
      And 查詢結果的 font_face_settings 應包含 "fontWeight" 為 "400"
      And 查詢結果的 font_face_settings 應包含 "fontDisplay" 為 "swap"
      And 查詢結果的 font_face_settings 應包含 "fontStretch" 為 "normal"
      And 查詢結果的 font_face_settings 應包含 "unicodeRange" 為 "U+0-FF"
      And 查詢結果的 font_face_settings 應包含 "src"

  # ==========================================================
  # parent 欄位
  # ==========================================================

  Rule: 後置（parent）- parent 欄位指向父字型家族

    Example: 字型面的 parent 為其父字型家族的 ID
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Dave" 查詢字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作成功
      And 查詢結果應包含欄位 "parent" 為 "FF-001"
