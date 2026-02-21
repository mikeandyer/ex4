Feature: 建立應用程式密碼
  作為用戶
  我想要建立應用程式密碼
  以便讓第三方應用程式透過 REST API 存取我的帳號

  # 參考: https://developer.wordpress.org/rest-api/reference/application-passwords/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立應用程式密碼
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 未認證用戶為用戶 "USER-01" 建立應用程式密碼，name 為 "My App"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 僅擁有者或 Administrator 可建立

    Example: 用戶為自己建立應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 為自己建立應用程式密碼，name 為 "My App"
      Then 操作成功

    Example: Administrator 為其他用戶建立應用程式密碼
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Admin" 為用戶 "USER-01" 建立應用程式密碼，name 為 "Admin Created App"
      Then 操作成功

    Example: Author 無法為他人建立應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      When 用戶 "Alice" 為用戶 "USER-02" 建立應用程式密碼，name 為 "My App"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法為他人建立應用程式密碼
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      When 用戶 "Charlie" 為用戶 "USER-02" 建立應用程式密碼，name 為 "My App"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 可為自己建立應用程式密碼
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Eve" 為自己建立應用程式密碼，name 為 "My App"
      Then 操作成功

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- name 為必填

    Example: 未提供 name 無法建立應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 為自己建立應用程式密碼，未提供 name
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  # ==========================================================
  # 成功建立
  # ==========================================================

  Rule: 後置（建立）- 成功建立後返回密碼明文

    Example: 建立應用程式密碼後回傳包含密碼明文
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 為自己建立應用程式密碼，name 為 "My App"
      Then 操作成功
      And 查詢結果應包含欄位 "uuid"
      And 查詢結果應包含欄位 "app_id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "password"
      And 查詢結果應包含欄位 "created"
      And 查詢結果的 name 應為 "My App"

    Example: 密碼明文僅在建立時返回一次
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 取得自己的應用程式密碼 "UUID-001"
      Then 操作成功
      And 查詢結果不應包含欄位 "password"

  # ==========================================================
  # 可選欄位
  # ==========================================================

  Rule: 後置（可選欄位）- 可指定 app_id

    Example: 建立時指定 app_id
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 為自己建立應用程式密碼，name 為 "My App"，app_id 為 "my-custom-app-id"
      Then 操作成功
      And 查詢結果的 app_id 應為 "my-custom-app-id"

    Example: 未指定 app_id 時自動產生
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 為自己建立應用程式密碼，name 為 "My App"
      Then 操作成功
      And 查詢結果的 app_id 不為空

  # ==========================================================
  # 不存在的用戶
  # ==========================================================

  Rule: 前置（存在性）- 目標用戶必須存在

    Example: 為不存在的用戶建立應用程式密碼回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 為用戶 "NONEXIST" 建立應用程式密碼，name 為 "My App"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"
