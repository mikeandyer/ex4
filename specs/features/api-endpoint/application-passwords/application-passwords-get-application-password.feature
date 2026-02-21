Feature: 取得單一應用程式密碼
  作為用戶
  我想要取得單一應用程式密碼的詳細資訊
  以便查看特定應用程式密碼的狀態

  # 參考: https://developer.wordpress.org/rest-api/reference/application-passwords/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法取得應用程式密碼
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 未認證用戶取得用戶 "USER-01" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 僅擁有者或 Administrator 可取得

    Example: 用戶取得自己的應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | app_id  | name   | created             | last_used           | last_ip       |
        | UUID-001 | APP-001 | My App | 2026-01-01T10:00:00 | 2026-01-15T08:00:00 | 192.168.1.100 |
      When 用戶 "Alice" 取得自己的應用程式密碼 "UUID-001"
      Then 操作成功
      And 查詢結果的 uuid 應為 "UUID-001"
      And 查詢結果的 name 應為 "My App"
      And 查詢結果的 app_id 應為 "APP-001"

    Example: Administrator 取得其他用戶的應用程式密碼
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得用戶 "USER-01" 的應用程式密碼 "UUID-001"
      Then 操作成功
      And 查詢結果的 name 應為 "My App"

    Example: Author 無法取得他人的應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 取得用戶 "USER-02" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得他人的應用程式密碼
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      And 用戶 "USER-02" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 取得用戶 "USER-02" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 不存在的資源
  # ==========================================================

  Rule: 前置（存在性）- 應用程式密碼必須存在

    Example: 取得不存在的應用程式密碼回傳 404
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 取得自己的應用程式密碼 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "application password not found"

    Example: 取得不存在用戶的應用程式密碼回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得用戶 "NONEXIST" 的應用程式密碼 "UUID-001"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（回應）- 回傳完整應用程式密碼資訊但不含密碼明文

    Example: 回應包含完整欄位但不含密碼明文
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | app_id  | name   | created             | last_used           | last_ip       |
        | UUID-001 | APP-001 | My App | 2026-01-01T10:00:00 | 2026-01-15T08:00:00 | 192.168.1.100 |
      When 用戶 "Alice" 取得自己的應用程式密碼 "UUID-001"
      Then 操作成功
      And 查詢結果應包含欄位 "uuid"
      And 查詢結果應包含欄位 "app_id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "created"
      And 查詢結果應包含欄位 "last_used"
      And 查詢結果應包含欄位 "last_ip"
      And 查詢結果不應包含欄位 "password"
