Feature: 建立字型面
  作為系統管理員
  我想要為字型家族新增字型面
  以便提供不同樣式與粗細的字型變體

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-faces-controller.php

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 未認證用戶為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os.woff2"}
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可建立字型面（edit_theme_options）

    Example: Editor 無法建立字型面
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Charlie" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os.woff2"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立字型面
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os.woff2"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立字型面
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Frank" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os.woff2"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父資源存在性
  # ==========================================================

  Rule: 前置（父資源）- 父字型家族必須存在

    Example: 為不存在的字型家族建立字型面回傳 404
      When 用戶 "Admin" 為字型家族 "NONEXIST" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os.woff2"}
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ==========================================================
  # 必填參數
  # ==========================================================

  Rule: 前置（參數）- font_face_settings 為必填且須為 JSON 字串

    Example: 未提供 font_face_settings 無法建立字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 為字型家族 "FF-001" 建立字型面但未提供 font_face_settings
      Then 操作失敗
      And 錯誤訊息應為 "font_face_settings is required"

    Example: font_face_settings 缺少 fontFamily 無法建立
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"src": "https://example.com/os.woff2"}
      Then 操作失敗
      And 錯誤訊息應為 "fontFamily is required"

    Example: font_face_settings 缺少 src 無法建立
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans"}
      Then 操作失敗
      And 錯誤訊息應為 "src is required"

  # ==========================================================
  # 成功建立
  # ==========================================================

  Rule: 後置（建立）- 成功建立字型面

    Example: 建立包含必填欄位的字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os-400.woff2"}
      Then 操作成功
      And 查詢結果的 font_face_settings 應包含 "fontFamily" 為 "Open Sans"
      And 查詢結果的 font_face_settings 應包含 "src"
      And 查詢結果應包含欄位 "parent"

    Example: 建立包含所有可選欄位的字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os-700i.woff2", "fontStyle": "italic", "fontWeight": "700", "fontDisplay": "swap", "fontStretch": "condensed", "unicodeRange": "U+0-FF", "preview": "https://example.com/preview.png"}
      Then 操作成功
      And 查詢結果的 font_face_settings 應包含 "fontStyle" 為 "italic"
      And 查詢結果的 font_face_settings 應包含 "fontWeight" 為 "700"
      And 查詢結果的 font_face_settings 應包含 "fontDisplay" 為 "swap"
      And 查詢結果的 font_face_settings 應包含 "fontStretch" 為 "condensed"
      And 查詢結果的 font_face_settings 應包含 "unicodeRange" 為 "U+0-FF"
      And 查詢結果的 font_face_settings 應包含 "preview"

  # ==========================================================
  # 建立後可查詢
  # ==========================================================

  Rule: 後置（可查詢）- 建立後可透過字型家族查詢

    Example: 建立字型面後可在字型面列表中查詢到
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 為字型家族 "FF-001" 建立字型面，font_face_settings 為 {"fontFamily": "Open Sans", "src": "https://example.com/os-400.woff2"}
      Then 操作成功
      When 用戶 "Admin" 查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 查詢結果應包含 1 個字型面
