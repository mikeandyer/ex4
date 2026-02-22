Feature: 刪除所有應用程式密碼
  作為用戶
  我想要一次刪除所有的應用程式密碼
  以便快速撤銷所有第三方應用程式的存取權限

  # 參考: https://developer.wordpress.org/rest-api/reference/application-passwords/
  # 端點: DELETE /api/users/{user_id}/application-passwords

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除所有應用程式密碼
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 未認證用戶刪除用戶 "USER-01" 的所有應用程式密碼
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 僅擁有者或 Administrator 可刪除全部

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
      And 查詢結果應包含欄位 "count" 為 3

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
      And 查詢結果應包含欄位 "count" 為 2

    Example: Author 無法刪除他人的所有應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除用戶 "USER-02" 的所有應用程式密碼
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法刪除他人的所有應用程式密碼
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 刪除用戶 "USER-02" 的所有應用程式密碼
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 不存在的用戶
  # ==========================================================

  Rule: 前置（存在性）- 用戶必須存在

    Example: 刪除不存在用戶的所有應用程式密碼回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 刪除用戶 "NONEXIST" 的所有應用程式密碼
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  # ==========================================================
  # 刪除後驗證
  # ==========================================================

  Rule: 後置（刪除驗證）- 刪除後用戶不再有任何應用程式密碼

    Example: 刪除全部後查詢應用程式密碼清單為空
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name       | created             |
        | UUID-001 | App One    | 2026-01-01T10:00:00 |
        | UUID-002 | App Two    | 2026-01-02T10:00:00 |
      When 用戶 "Alice" 刪除自己的所有應用程式密碼
      Then 操作成功
      When 用戶 "Alice" 查詢自己的應用程式密碼清單
      Then 操作成功
      And 查詢結果應為空陣列

  # ==========================================================
  # 邊界情況
  # ==========================================================

  Rule: 後置（邊界）- 無應用程式密碼時刪除全部

    Example: 用戶無應用程式密碼時刪除全部仍成功
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 刪除自己的所有應用程式密碼
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true
      And 查詢結果應包含欄位 "count" 為 0
