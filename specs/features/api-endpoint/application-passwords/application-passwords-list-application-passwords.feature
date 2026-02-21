Feature: 應用程式密碼列表
  作為用戶
  我想要查詢應用程式密碼列表
  以便管理我的應用程式密碼

  # 參考: https://developer.wordpress.org/rest-api/reference/application-passwords/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢應用程式密碼列表
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 未認證用戶查詢用戶 "USER-01" 的應用程式密碼列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- Administrator 可查詢任意用戶的應用程式密碼

    Example: Administrator 查詢其他用戶的應用程式密碼列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有以下應用程式密碼：
        | uuid     | name       | created             |
        | UUID-001 | My App     | 2026-01-01T10:00:00 |
        | UUID-002 | Other App  | 2026-01-02T10:00:00 |
      When 用戶 "Admin" 查詢用戶 "USER-01" 的應用程式密碼列表
      Then 操作成功
      And 查詢結果應包含 2 組應用程式密碼

  Rule: 前置（權限）- 用戶可查詢自己的應用程式密碼

    Example: 用戶查詢自己的應用程式密碼列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name       | created             |
        | UUID-001 | My App     | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 查詢自己的應用程式密碼列表
      Then 操作成功
      And 查詢結果應包含 1 組應用程式密碼

  Rule: 前置（權限）- 非 Administrator 無法查詢他人的應用程式密碼

    Example: Author 無法查詢他人的應用程式密碼列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      When 用戶 "Alice" 查詢用戶 "USER-02" 的應用程式密碼列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢他人的應用程式密碼列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      When 用戶 "Charlie" 查詢用戶 "USER-02" 的應用程式密碼列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢他人的應用程式密碼列表
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下用戶：
        | id      | username | name | roles  |
        | USER-02 | bob      | Bob  | author |
      When 用戶 "Eve" 查詢用戶 "USER-02" 的應用程式密碼列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回應用程式密碼的基本資訊

    Example: 查詢結果包含完整欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | app_id  | name   | created             | last_used           | last_ip       |
        | UUID-001 | APP-001 | My App | 2026-01-01T10:00:00 | 2026-01-15T08:00:00 | 192.168.1.100 |
      When 用戶 "Alice" 查詢自己的應用程式密碼列表
      Then 操作成功
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "uuid"
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "app_id"
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "name"
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "created"
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "last_used"
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "last_ip"

    Example: 查詢結果不包含密碼明文
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 查詢自己的應用程式密碼列表
      Then 操作成功
      And 查詢結果中第 1 組應用程式密碼不應包含欄位 "password"

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無應用程式密碼時返回空陣列

    Example: 用戶無應用程式密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 無應用程式密碼
      When 用戶 "Alice" 查詢自己的應用程式密碼列表
      Then 操作成功
      And 查詢結果應包含 0 組應用程式密碼

  # ==========================================================
  # 不存在的用戶
  # ==========================================================

  Rule: 前置（存在性）- 目標用戶必須存在

    Example: 查詢不存在用戶的應用程式密碼列表回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢用戶 "NONEXIST" 的應用程式密碼列表
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: edit context 包含完整欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 查詢自己的應用程式密碼列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "uuid"
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "name"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 用戶 "Alice" 有以下應用程式密碼：
        | uuid     | name   | created             |
        | UUID-001 | My App | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 查詢自己的應用程式密碼列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "uuid"
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "name"
