Feature: CheckUpdateCommentPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求無法更新留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統驗證更新留言權限，commentId "COMMENT-001"，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Editor 以上

    Example: Author 無法更新留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統驗證更新留言權限，commentId "COMMENT-001"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 留言必須存在

    Example: 留言不存在時操作失敗
      When 系統驗證更新留言權限，commentId "COMMENT-NONEXISTENT"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  Rule: 前置（參數）- commentId 為必要參數

    Example: 未指定 commentId 時操作失敗
      When 系統驗證更新留言權限，commentId ""，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 具備更新留言權限時操作成功

    Example: Editor 驗證更新留言權限成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統驗證更新留言權限，commentId "COMMENT-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
