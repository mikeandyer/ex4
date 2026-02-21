Feature: 更新留言
  作為編輯或管理員
  我想要更新留言的內容或狀態
  以便審核或修正留言

  # 參考: https://developer.wordpress.org/rest-api/reference/comments/#update-a-comment

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Old content | approve |
      When 未認證用戶更新留言 "CMT-001"，內容為 "New content"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需要 moderate_comments 能力（Editor+）

    Example: Editor 可更新留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Old content | approve |
      When 用戶 "Charlie" 更新留言 "CMT-001"，內容為 "Updated content"
      Then 操作成功
      And 留言 "CMT-001" 的 content raw 應為 "Updated content"

    Example: Administrator 可更新留言
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Old content | approve |
      When 用戶 "Admin" 更新留言 "CMT-001"，內容為 "Admin updated"
      Then 操作成功
      And 留言 "CMT-001" 的 content raw 應為 "Admin updated"

    Example: Author 無法更新留言
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Old content | approve |
      When 用戶 "Alice" 更新留言 "CMT-001"，內容為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | My comment  | approve |
      When 用戶 "Bob" 更新留言 "CMT-001"，內容為 "Cannot edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 留言必須存在

    Example: 更新不存在的留言回傳 404
      When 用戶 "Charlie" 更新留言 "NONEXIST"，內容為 "New content"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  # ==========================================================
  # 更新內容
  # ==========================================================

  Rule: 後置（更新）- 可更新留言內容

    Example: 更新留言內容
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Old content | approve |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | content     |
        | New content |
      Then 操作成功
      And 留言 "CMT-001" 的 content raw 應為 "New content"

  # ==========================================================
  # 更新狀態（審核）
  # ==========================================================

  Rule: 後置（審核）- Editor+ 可變更留言狀態

    Example: 將 hold 留言核准為 approve
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status |
        | CMT-001 | POST-001 | Visitor     | Pending   | hold   |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | status  |
        | approve |
      Then 操作成功
      And 留言 "CMT-001" 的 status 應為 "approve"

    Example: 將 approve 留言標記為 spam
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Spammer     | Buy now!!! | approve |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | status |
        | spam   |
      Then 操作成功
      And 留言 "CMT-001" 的 status 應為 "spam"

    Example: 將留言狀態改為 hold（待審核）
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  |
        | CMT-001 | POST-001 | Bob         | Comment   | approve |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | status |
        | hold   |
      Then 操作成功
      And 留言 "CMT-001" 的 status 應為 "hold"

  # ==========================================================
  # 更新作者資訊
  # ==========================================================

  Rule: 後置（更新）- 可更新留言的作者資訊

    Example: 更新留言的 author_name
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  |
        | CMT-001 | POST-001 | OldName     | Comment   | approve |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | author_name |
        | NewName     |
      Then 操作成功
      And 留言 "CMT-001" 的 author_name 應為 "NewName"

    Example: 更新留言的 author_email
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | author_email      | content   | status  |
        | CMT-001 | POST-001 | Bob         | old@example.com   | Comment   | approve |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | author_email      |
        | new@example.com   |
      Then 操作成功
      And 留言 "CMT-001" 的 author_email 應為 "new@example.com"

    Example: 更新留言的 author_url
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | author_url          | content   | status  |
        | CMT-001 | POST-001 | Bob         | https://old.com     | Comment   | approve |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | author_url          |
        | https://new.com     |
      Then 操作成功
      And 留言 "CMT-001" 的 author_url 應為 "https://new.com"

  # ==========================================================
  # 更新日期
  # ==========================================================

  Rule: 後置（更新）- 可更新留言日期

    Example: 更新留言日期
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  | date                |
        | CMT-001 | POST-001 | Bob         | Comment   | approve | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | date                |
        | 2026-02-01T10:00:00 |
      Then 操作成功
      And 留言 "CMT-001" 的 date 應為 "2026-02-01T10:00:00"

  # ==========================================================
  # 更新 meta
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新留言的 meta
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  |
        | CMT-001 | POST-001 | Bob         | Comment   | approve |
      When 用戶 "Charlie" 更新留言 "CMT-001"，meta 為 {"flagged": "true"}
      Then 操作成功
      And 留言 "CMT-001" 的 meta 應包含 "flagged" 為 "true"

  # ==========================================================
  # 完整欄位更新
  # ==========================================================

  Rule: 後置（完整更新）- 可同時更新多個欄位

    Example: 同時更新內容和狀態
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status |
        | CMT-001 | POST-001 | Visitor     | Spam text   | hold   |
      When 用戶 "Charlie" 更新留言 "CMT-001"：
        | content          | status  |
        | Cleaned content  | approve |
      Then 操作成功
      And 留言 "CMT-001" 的 content raw 應為 "Cleaned content"
      And 留言 "CMT-001" 的 status 應為 "approve"
