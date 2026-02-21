Feature: 刪除文章修訂版本
  作為文章作者或編輯
  我想要刪除文章的修訂版本
  以便清理不需要的歷史記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/post-revisions/#delete-a-post-revision

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除修訂版本
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 未認證用戶刪除文章 "POST-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需具備父文章的編輯權限

    Example: Author 可刪除自己文章的修訂版本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功

    Example: Editor 可刪除他人文章的修訂版本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功

    Example: Administrator 可刪除任何文章的修訂版本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功

    Example: Author 無法刪除他人文章的修訂版本
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Bob" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除修訂版本
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除修訂版本
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Eve" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 父文章與修訂版本必須存在

    Example: 父文章不存在回傳 404
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 刪除文章 "NONEXIST" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

    Example: 修訂版本不存在回傳 404
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Alice" 刪除文章 "POST-001" 的修訂版本 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

    Example: 修訂版本不屬於指定的父文章回傳 404
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Post One  | PUBLISH |
        | POST-002 | Alice  | Post Two  | PUBLISH |
      And 文章 "POST-002" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | Post Two v1  | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ==========================================================
  # force=true 必要性
  # ==========================================================

  Rule: 前置（參數）- 必須帶 force=true 參數

    Example: 不帶 force 參數無法刪除修訂版本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除文章 "POST-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

    Example: force=false 時無法刪除修訂版本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 false
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

  # ==========================================================
  # 永久刪除行為
  # ==========================================================

  Rule: 後置（永久刪除）- 修訂版本永久從資料庫中移除

    Example: 刪除修訂版本後從系統中移除
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | My Post v2 | 2026-01-02T10:00:00 |
      When 用戶 "Alice" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 系統中應不存在修訂版本 "REV-001"
      And 文章 "POST-001" 的修訂版本數量應為 1

    Example: 刪除修訂版本回傳被刪除的修訂版本資訊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "parent" 為 "POST-001"

  # ==========================================================
  # 刪除不影響父文章
  # ==========================================================

  Rule: 後置（隔離）- 刪除修訂版本不影響父文章

    Example: 刪除修訂版本後父文章仍然存在
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      And 文章 "POST-001" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Alice  | My Post v1 | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除文章 "POST-001" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 文章 "POST-001" 應仍然存在
      And 文章 "POST-001" 的狀態應為 "PUBLISH"
