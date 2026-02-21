Feature: 刪除字型家族
  作為系統管理員
  我想要刪除不需要的字型家族
  以便清理網站中未使用的字型資源

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-families-controller.php

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 未認證用戶刪除字型家族 "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可刪除字型家族

    Example: Editor 無法刪除字型家族
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Charlie" 刪除字型家族 "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除字型家族
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Dave" 刪除字型家族 "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除字型家族
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Frank" 刪除字型家族 "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 字型家族必須存在

    Example: 刪除不存在的字型家族回傳 404
      When 用戶 "Admin" 刪除字型家族 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ==========================================================
  # 不支援回收桶
  # ==========================================================

  Rule: 前置（force 必填）- 字型家族不支援回收桶，必須使用 force=true

    Example: 未指定 force 時無法刪除字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 刪除字型家族 "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "font families do not support trashing"

    Example: force=false 時無法刪除字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 刪除字型家族 "FF-001"，force 為 false
      Then 操作失敗
      And 錯誤訊息應為 "font families do not support trashing"

  # ==========================================================
  # 成功刪除
  # ==========================================================

  Rule: 後置（刪除）- force=true 時成功永久刪除字型家族

    Example: 使用 force=true 刪除字型家族
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 刪除字型家族 "FF-001"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true

    Example: 刪除後再查詢應回傳 404
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 刪除字型家族 "FF-001"，force 為 true
      Then 操作成功
      When 用戶 "Admin" 查詢字型家族 "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ==========================================================
  # 連帶刪除字型面
  # ==========================================================

  Rule: 後置（連帶刪除）- 刪除字型家族同時移除關聯的字型面

    Example: 刪除字型家族後關聯字型面也被移除
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
        | FC-002 | Open Sans  | italic    | 400        |
      When 用戶 "Admin" 刪除字型家族 "FF-001"，force 為 true
      Then 操作成功
      And 系統中應不存在字型面 "FC-001"
      And 系統中應不存在字型面 "FC-002"

  # ==========================================================
  # 隔離性
  # ==========================================================

  Rule: 後置（隔離）- 刪除一個字型家族不影響其他字型家族

    Example: 刪除一個字型家族後其他字型家族不受影響
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
        | FF-002 | Roboto    | roboto    | 'Roboto', sans-serif    |
      When 用戶 "Admin" 刪除字型家族 "FF-001"，force 為 true
      Then 操作成功
      When 用戶 "Admin" 查詢字型家族列表
      Then 操作成功
      And 查詢結果應包含 1 個字型家族
      And 第 1 個字型家族的 font_family_settings 應包含 "name" 為 "Roboto"
