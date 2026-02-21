Feature: 建立字型家族
  作為系統管理員
  我想要建立新的字型家族
  以便在網站中使用自訂字型

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-families-controller.php

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立字型家族
      When 未認證用戶建立字型家族，font_family_settings 為 {"name": "Open Sans", "slug": "open-sans", "fontFamily": "'Open Sans', sans-serif"}
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可建立字型家族（edit_theme_options）

    Example: Editor 無法建立字型家族
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立字型家族，font_family_settings 為 {"name": "Open Sans", "slug": "open-sans", "fontFamily": "'Open Sans', sans-serif"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立字型家族
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立字型家族，font_family_settings 為 {"name": "Open Sans", "slug": "open-sans", "fontFamily": "'Open Sans', sans-serif"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立字型家族
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立字型家族，font_family_settings 為 {"name": "Open Sans", "slug": "open-sans", "fontFamily": "'Open Sans', sans-serif"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立字型家族
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 建立字型家族，font_family_settings 為 {"name": "Open Sans", "slug": "open-sans", "fontFamily": "'Open Sans', sans-serif"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 必填參數
  # ==========================================================

  Rule: 前置（參數）- font_family_settings 為必填

    Example: 未提供 font_family_settings 無法建立字型家族
      When 用戶 "Admin" 建立字型家族但未提供 font_family_settings
      Then 操作失敗
      And 錯誤訊息應為 "font_family_settings is required"

    Example: font_family_settings 缺少 name 無法建立
      When 用戶 "Admin" 建立字型家族，font_family_settings 為 {"slug": "open-sans", "fontFamily": "'Open Sans', sans-serif"}
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

    Example: font_family_settings 缺少 slug 無法建立
      When 用戶 "Admin" 建立字型家族，font_family_settings 為 {"name": "Open Sans", "fontFamily": "'Open Sans', sans-serif"}
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

    Example: font_family_settings 缺少 fontFamily 無法建立
      When 用戶 "Admin" 建立字型家族，font_family_settings 為 {"name": "Open Sans", "slug": "open-sans"}
      Then 操作失敗
      And 錯誤訊息應為 "fontFamily is required"

  # ==========================================================
  # Slug 唯一性
  # ==========================================================

  Rule: 前置（唯一性）- slug 必須唯一

    Example: slug 重複時無法建立字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 建立字型家族，font_family_settings 為 {"name": "Another Font", "slug": "open-sans", "fontFamily": "'Another Font', sans-serif"}
      Then 操作失敗
      And 錯誤訊息應為 "slug already exists"

  # ==========================================================
  # 成功建立
  # ==========================================================

  Rule: 後置（建立）- 成功建立字型家族

    Example: 建立包含必填欄位的字型家族
      When 用戶 "Admin" 建立字型家族，font_family_settings 為 {"name": "Roboto", "slug": "roboto", "fontFamily": "'Roboto', sans-serif"}
      Then 操作成功
      And 查詢結果的 font_family_settings 應包含 "name" 為 "Roboto"
      And 查詢結果的 font_family_settings 應包含 "slug" 為 "roboto"
      And 查詢結果的 font_family_settings 應包含 "fontFamily" 為 "'Roboto', sans-serif"

    Example: 建立包含所有欄位的字型家族
      When 用戶 "Admin" 建立字型家族：
        | font_family_settings                                                                                            | theme_json_version |
        | {"name": "Lato", "slug": "lato", "fontFamily": "'Lato', sans-serif", "preview": "https://example.com/lato.png"} | 3                  |
      Then 操作成功
      And 查詢結果的 font_family_settings 應包含 "name" 為 "Lato"
      And 查詢結果的 font_family_settings 應包含 "slug" 為 "lato"
      And 查詢結果的 font_family_settings 應包含 "preview" 為 "https://example.com/lato.png"
      And 查詢結果應包含欄位 "theme_json_version" 為 3

  # ==========================================================
  # 預設值
  # ==========================================================

  Rule: 後置（預設值）- theme_json_version 預設為 3

    Example: 未指定 theme_json_version 時預設為 3
      When 用戶 "Admin" 建立字型家族，font_family_settings 為 {"name": "Montserrat", "slug": "montserrat", "fontFamily": "'Montserrat', sans-serif"}
      Then 操作成功
      And 查詢結果應包含欄位 "theme_json_version" 為 3

  # ==========================================================
  # 建立後可查詢
  # ==========================================================

  Rule: 後置（可查詢）- 建立後可透過 ID 查詢

    Example: 建立字型家族後可查詢
      When 用戶 "Admin" 建立字型家族，font_family_settings 為 {"name": "Inter", "slug": "inter", "fontFamily": "'Inter', sans-serif"}
      Then 操作成功
      When 用戶 "Admin" 查詢剛建立的字型家族
      Then 操作成功
      And 查詢結果的 font_family_settings 應包含 "name" 為 "Inter"
      And 查詢結果的 font_faces 應包含 0 個字型面
