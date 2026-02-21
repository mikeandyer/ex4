Feature: 更新字型家族
  作為系統管理員
  我想要更新字型家族的設定
  以便調整字型名稱或樣式設定

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-families-controller.php

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 未認證用戶更新字型家族 "FF-001"，font_family_settings 為 {"name": "New Name"}
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可更新字型家族（edit_theme_options）

    Example: Editor 無法更新字型家族
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Charlie" 更新字型家族 "FF-001"，font_family_settings 為 {"name": "New Name"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新字型家族
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Alice" 更新字型家族 "FF-001"，font_family_settings 為 {"name": "New Name"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新字型家族
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 更新字型家族 "FF-001"，font_family_settings 為 {"name": "New Name"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新字型家族
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Frank" 更新字型家族 "FF-001"，font_family_settings 為 {"name": "New Name"}
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 字型家族必須存在

    Example: 更新不存在的字型家族回傳 404
      When 用戶 "Admin" 更新字型家族 "NONEXIST"，font_family_settings 為 {"name": "New Name"}
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ==========================================================
  # 成功更新
  # ==========================================================

  Rule: 後置（更新）- 成功更新字型家族設定

    Example: 更新字型家族名稱
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 更新字型家族 "FF-001"，font_family_settings 為 {"name": "Open Sans Updated"}
      Then 操作成功
      And 查詢結果的 font_family_settings 應包含 "name" 為 "Open Sans Updated"

    Example: 更新字型家族的 fontFamily
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 更新字型家族 "FF-001"，font_family_settings 為 {"fontFamily": "'Open Sans', Arial, sans-serif"}
      Then 操作成功
      And 查詢結果的 font_family_settings 應包含 "fontFamily" 為 "'Open Sans', Arial, sans-serif"

    Example: 更新字型家族的 preview
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 更新字型家族 "FF-001"，font_family_settings 為 {"preview": "https://example.com/new-preview.png"}
      Then 操作成功
      And 查詢結果的 font_family_settings 應包含 "preview" 為 "https://example.com/new-preview.png"

  # ==========================================================
  # Slug 不可變更
  # ==========================================================

  Rule: 前置（不可變更）- slug 建立後不可變更

    Example: 嘗試變更 slug 時應被忽略或回傳錯誤
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 更新字型家族 "FF-001"，font_family_settings 為 {"slug": "new-slug"}
      Then 操作失敗
      And 錯誤訊息應為 "slug is immutable"

  # ==========================================================
  # 更新後驗證
  # ==========================================================

  Rule: 後置（驗證）- 更新後可查詢到新值

    Example: 更新後查詢確認值已變更
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 更新字型家族 "FF-001"，font_family_settings 為 {"name": "Open Sans Pro", "fontFamily": "'Open Sans Pro', sans-serif"}
      Then 操作成功
      When 用戶 "Admin" 查詢字型家族 "FF-001"
      Then 操作成功
      And 查詢結果的 font_family_settings 應包含 "name" 為 "Open Sans Pro"
      And 查詢結果的 font_family_settings 應包含 "fontFamily" 為 "'Open Sans Pro', sans-serif"
      And 查詢結果的 font_family_settings 應包含 "slug" 為 "open-sans"
