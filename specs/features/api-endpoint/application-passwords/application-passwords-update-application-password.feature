Feature: 更新應用程式密碼
  作為用戶
  我想要更新應用程式密碼的名稱
  以便更好地識別不同的應用程式密碼

  # 參考: https://developer.wordpress.org/rest-api/reference/application-passwords/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新應用程式密碼
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 未認證用戶更新用戶 "USER-01" 的應用程式密碼 "UUID-001"，name 為 "New Name"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 僅擁有者或 Administrator 可更新

    Example: 用戶更新自己的應用程式密碼名稱
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name     | created             |
        | UUID-001 | Old Name | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 更新自己的應用程式密碼 "UUID-001"，name 為 "New Name"
      Then 操作成功
      And 查詢結果的 name 應為 "New Name"

    Example: Administrator 更新其他用戶的應用程式密碼
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name     | created             |
        | UUID-001 | Old Name | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 更新用戶 "USER-01" 的應用程式密碼 "UUID-001"，name 為 "Admin Updated"
      Then 操作成功
      And 查詢結果的 name 應為 "Admin Updated"

    Example: Author 無法更新他人的應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 更新用戶 "USER-02" 的應用程式密碼 "UUID-001"，name 為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法更新他人的應用程式密碼
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 更新用戶 "USER-02" 的應用程式密碼 "UUID-001"，name 為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新他人的應用程式密碼
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Eve" 更新用戶 "USER-02" 的應用程式密碼 "UUID-001"，name 為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 不存在的資源
  # ==========================================================

  Rule: 前置（存在性）- 應用程式密碼必須存在

    Example: 更新不存在的應用程式密碼回傳 404
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 更新自己的應用程式密碼 "NONEXIST"，name 為 "New Name"
      Then 操作失敗
      And 錯誤訊息應為 "application password not found"

    Example: 更新不存在用戶的應用程式密碼回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新用戶 "NONEXIST" 的應用程式密碼 "UUID-001"，name 為 "New Name"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  # ==========================================================
  # 回應結構
  # ==========================================================

  Rule: 後置（回應）- 更新後回傳完整資訊但不含密碼明文

    Example: 更新後回傳不含密碼明文的完整資訊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name     | created             |
        | UUID-001 | Old Name | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 更新自己的應用程式密碼 "UUID-001"，name 為 "New Name"
      Then 操作成功
      And 查詢結果應包含欄位 "uuid"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "app_id"
      And 查詢結果應包含欄位 "created"
      And 查詢結果不應包含欄位 "password"
