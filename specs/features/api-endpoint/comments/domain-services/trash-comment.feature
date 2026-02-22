Feature: TrashComment

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 留言必須存在

    Example: 留言不存在時操作失敗
      When 系統對留言 "COMMENT-NONEXISTENT" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求無法刪除留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統對留言 "COMMENT-001" 移至回收桶，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Editor 以上

    Example: Author 無法刪除留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統對留言 "COMMENT-001" 移至回收桶，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- commentId 為必要參數

    Example: 未指定 commentId 時操作失敗
      When 系統對留言 "" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 留言狀態應變更為 trash

    Example: 從 approve 移至回收桶
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統對留言 "COMMENT-001" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 留言 "COMMENT-001" 的 status 應為 "trash"

    Example: 從 hold 移至回收桶
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "hold"
      When 系統對留言 "COMMENT-001" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 留言 "COMMENT-001" 的 status 應為 "trash"

    Example: 從 spam 移至回收桶
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "spam"
      When 系統對留言 "COMMENT-001" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 留言 "COMMENT-001" 的 status 應為 "trash"

  Rule: 後置（狀態）- 回收桶中的留言仍可被 Editor 以上查詢

    Example: Editor 可查詢回收桶中的留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "trash"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"，context "view"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 文章的 comment_count 應相應更新

    Example: 刪除留言後文章 comment_count 更新
      Given 系統中有文章 "POST-001"，作者 "Alice"，comment_count 5
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統對留言 "COMMENT-001" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 文章 "POST-001" 的 comment_count 應為 4
