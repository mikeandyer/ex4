Feature: ForceDeleteComment

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 留言必須存在

    Example: 留言不存在時操作失敗
      When 系統永久刪除留言 "COMMENT-NONEXISTENT"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求無法永久刪除留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統永久刪除留言 "COMMENT-001"，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Editor 以上

    Example: Author 無法永久刪除留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統永久刪除留言 "COMMENT-001"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- commentId 為必要參數

    Example: 未指定 commentId 時操作失敗
      When 系統永久刪除留言 ""，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 留言應從資料庫中永久移除

    Example: 永久刪除留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統永久刪除留言 "COMMENT-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功

  Rule: 後置（狀態）- 留言的所有 comment_meta 應一併移除

    Example: 刪除留言時 comment_meta 一併移除
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      And 留言 "COMMENT-001" 有中繼資料 "custom_key" 值為 "custom_value"
      When 系統永久刪除留言 "COMMENT-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 留言 "COMMENT-001" 的中繼資料應為空

  Rule: 後置（狀態）- 子留言不會被連帶刪除仍保留在資料庫中

    Example: 刪除父留言時子留言保留
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-PARENT"，post "POST-001"，status "approve"
      And 系統中有留言 "COMMENT-CHILD"，post "POST-001"，status "approve"，parent "COMMENT-PARENT"
      When 系統永久刪除留言 "COMMENT-PARENT"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 留言 "COMMENT-CHILD" 應仍存在

  Rule: 後置（狀態）- 可永久刪除任何狀態的留言

    Example: 永久刪除 trash 狀態的留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "trash"
      When 系統永久刪除留言 "COMMENT-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功

    Example: 永久刪除 approve 狀態的留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統永久刪除留言 "COMMENT-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功

  Rule: 後置（狀態）- 文章的 comment_count 應相應更新

    Example: 永久刪除留言後文章 comment_count 更新
      Given 系統中有文章 "POST-001"，作者 "Alice"，comment_count 5
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統永久刪除留言 "COMMENT-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 文章 "POST-001" 的 comment_count 應為 4
