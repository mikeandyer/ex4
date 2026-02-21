Feature: 刪除字型面
  作為系統管理員
  我想要刪除不需要的字型面
  以便清理字型家族中未使用的字型變體

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-font-faces-controller.php
  # 注意: 字型面沒有更新端點，如需修改必須刪除後重新建立

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 未認證用戶刪除字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可刪除字型面

    Example: Contributor 無法刪除字型面
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Dave" 刪除字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除字型面
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Frank" 刪除字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父資源存在性
  # ==========================================================

  Rule: 前置（父資源）- 父字型家族必須存在

    Example: 父字型家族不存在時回傳 404
      When 用戶 "Admin" 刪除字型家族 "NONEXIST" 的字型面 "FC-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ==========================================================
  # 存在性與歸屬
  # ==========================================================

  Rule: 前置（存在性）- 字型面必須存在且屬於指定父字型家族

    Example: 刪除不存在的字型面回傳 404
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      When 用戶 "Admin" 刪除字型家族 "FF-001" 的字型面 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  # ==========================================================
  # 不支援回收桶
  # ==========================================================

  Rule: 前置（force 必填）- 字型面不支援回收桶，必須使用 force=true

    Example: 未指定 force 時無法刪除字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Admin" 刪除字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "font faces do not support trashing"

  # ==========================================================
  # 成功刪除
  # ==========================================================

  Rule: 後置（刪除）- force=true 時成功永久刪除字型面

    Example: 使用 force=true 刪除字型面
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Admin" 刪除字型家族 "FF-001" 的字型面 "FC-001"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true

    Example: 刪除後再查詢應回傳 404
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
      When 用戶 "Admin" 刪除字型家族 "FF-001" 的字型面 "FC-001"，force 為 true
      Then 操作成功
      When 用戶 "Admin" 查詢字型家族 "FF-001" 的字型面 "FC-001"
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  # ==========================================================
  # 隔離性
  # ==========================================================

  Rule: 後置（隔離）- 刪除一個字型面不影響同字型家族的其他字型面

    Example: 刪除一個字型面後其他字型面不受影響
      Given 系統中有以下字型家族：
        | id     | name      | slug      | fontFamily              |
        | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
      And 字型家族 "FF-001" 有以下字型面：
        | id     | fontFamily | fontStyle | fontWeight |
        | FC-001 | Open Sans  | normal    | 400        |
        | FC-002 | Open Sans  | italic    | 400        |
        | FC-003 | Open Sans  | normal    | 700        |
      When 用戶 "Admin" 刪除字型家族 "FF-001" 的字型面 "FC-001"，force 為 true
      Then 操作成功
      When 用戶 "Admin" 查詢字型家族 "FF-001" 的字型面列表
      Then 操作成功
      And 查詢結果應包含 2 個字型面
