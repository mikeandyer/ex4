Feature: 刪除應用程式密碼
  作為用戶
  我想要刪除應用程式密碼
  以便撤銷第三方應用程式的存取權限

  # 參考: https://developer.wordpress.org/rest-api/reference/application-passwords/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除應用程式密碼
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 未認證用戶刪除用戶 "USER-01" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 僅擁有者或 Administrator 可刪除

    Example: 用戶刪除自己的應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除自己的應用程式密碼 "UUID-001"
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true

    Example: Administrator 刪除其他用戶的應用程式密碼
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除用戶 "USER-01" 的應用程式密碼 "UUID-001"
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true

    Example: Author 無法刪除他人的應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除用戶 "USER-02" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法刪除他人的應用程式密碼
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 刪除用戶 "USER-02" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除他人的應用程式密碼
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Eve" 刪除用戶 "USER-02" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 不存在的資源
  # ==========================================================

  Rule: 前置（存在性）- 應用程式密碼必須存在

    Example: 刪除不存在的應用程式密碼回傳 404
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 刪除自己的應用程式密碼 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "application password not found"

    Example: 刪除不存在用戶的應用程式密碼回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 刪除用戶 "NONEXIST" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  # ==========================================================
  # 刪除全部應用程式密碼
  # ==========================================================

  Rule: 後置（刪除全部）- 可一次刪除用戶的所有應用程式密碼

    Example: 用戶刪除自己的所有應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name       | created             |
        | UUID-001 | App One    | 2026-01-01T10:00:00 |
        | UUID-002 | App Two    | 2026-01-02T10:00:00 |
        | UUID-003 | App Three  | 2026-01-03T10:00:00 |
      When 用戶 "Alice" 刪除自己的所有應用程式密碼
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true

    Example: Administrator 刪除其他用戶的所有應用程式密碼
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name    | created             |
        | UUID-001 | App One | 2026-01-01T10:00:00 |
        | UUID-002 | App Two | 2026-01-02T10:00:00 |
      When 用戶 "Admin" 刪除用戶 "USER-01" 的所有應用程式密碼
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true

  # ==========================================================
  # 刪除後驗證
  # ==========================================================

  Rule: 後置（刪除驗證）- 刪除後無法再取得該應用程式密碼

    Example: 刪除後查詢該應用程式密碼回傳 404
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除自己的應用程式密碼 "UUID-001"
      Then 操作成功
      When 用戶 "Alice" 取得自己的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "application password not found"
