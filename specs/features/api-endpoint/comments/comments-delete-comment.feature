Feature: 刪除留言
  作為編輯或管理員
  我想要刪除留言
  以便移除不需要的留言

  # 參考: https://developer.wordpress.org/rest-api/reference/comments/#delete-a-comment

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      When 未認證用戶刪除留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需要 moderate_comments 能力（Editor+）

    Example: Editor 可刪除留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      When 用戶 "Charlie" 刪除留言 "CMT-001"
      Then 操作成功

    Example: Administrator 可刪除留言
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      When 用戶 "Admin" 刪除留言 "CMT-001"
      Then 操作成功

    Example: Author 無法刪除留言
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      When 用戶 "Alice" 刪除留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      When 用戶 "Bob" 刪除留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 留言必須存在

    Example: 刪除不存在的留言回傳 404
      When 用戶 "Charlie" 刪除留言 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  # ==========================================================
  # 移至回收桶（預設行為）
  # ==========================================================

  Rule: 後置（回收桶）- 預設刪除移至回收桶

    Example: 刪除留言預設移至回收桶
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      When 用戶 "Charlie" 刪除留言 "CMT-001"
      Then 操作成功
      And 留言 "CMT-001" 的 status 應為 "trash"

    Example: 刪除後回傳留言資訊（含 trash 狀態）
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      When 用戶 "Charlie" 刪除留言 "CMT-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

    Example: 回收桶中的留言仍可被 Editor 查詢
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content        | status |
        | CMT-001 | POST-001 | Bob         | Trashed comment| trash  |
      When 用戶 "Charlie" 查詢留言 "CMT-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

    Example: 可將 hold 狀態留言移至回收桶
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status |
        | CMT-001 | POST-001 | Visitor     | Pending    | hold   |
      When 用戶 "Charlie" 刪除留言 "CMT-001"
      Then 操作成功
      And 留言 "CMT-001" 的 status 應為 "trash"

    Example: 可將 spam 留言移至回收桶
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status |
        | CMT-001 | POST-001 | Spammer     | Buy now!!! | spam   |
      When 用戶 "Charlie" 刪除留言 "CMT-001"
      Then 操作成功
      And 留言 "CMT-001" 的 status 應為 "trash"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除

    Example: 永久刪除 trash 留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status |
        | CMT-001 | POST-001 | Bob         | My comment | trash  |
      When 用戶 "Charlie" 永久刪除留言 "CMT-001"
      Then 操作成功
      And 系統中應不存在留言 "CMT-001"

    Example: 可永久刪除非 trash 狀態的留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      When 用戶 "Charlie" 永久刪除留言 "CMT-001"
      Then 操作成功
      And 系統中應不存在留言 "CMT-001"

    Example: 永久刪除同時移除 comment_meta
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | My comment | approve |
      And 留言 "CMT-001" 有 meta "flagged" 為 "true"
      When 用戶 "Charlie" 永久刪除留言 "CMT-001"
      Then 操作成功
      And 系統中應不存在留言 "CMT-001"

    Example: 永久刪除留言後其子留言仍存在
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | parent  | status  |
        | CMT-001 | POST-001 | Alice       | Parent     | 0       | approve |
        | CMT-002 | POST-001 | Bob         | Child      | CMT-001 | approve |
      When 用戶 "Charlie" 永久刪除留言 "CMT-001"
      Then 操作成功
      And 系統中應不存在留言 "CMT-001"
      And 留言 "CMT-002" 仍然存在

  # ----------------------------------------------------------

  Rule: 前置（權限）- 永久刪除需 Editor+ 認證

    Example: Author 無法永久刪除留言
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status |
        | CMT-001 | POST-001 | Bob         | My comment | trash  |
      When 用戶 "Alice" 永久刪除留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: 未認證用戶無法永久刪除留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status |
        | CMT-001 | POST-001 | Bob         | My comment | trash  |
      When 未認證用戶永久刪除留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"
