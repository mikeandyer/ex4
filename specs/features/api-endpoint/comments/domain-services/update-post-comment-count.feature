Feature: UpdatePostCommentCount

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統更新文章 "POST-NONEXISTENT" 的留言計數
      Then 操作失敗

  Rule: 前置（參數）- post_id 為必要參數

    Example: 未指定 post_id 時操作失敗
      When 系統更新文章 "" 的留言計數
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 文章的 comment_count 應更新為正確的留言數量

    Example: 新增留言後 comment_count 遞增
      Given 系統中有文章 "POST-001"，作者 "Alice"，comment_count 5
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統更新文章 "POST-001" 的留言計數
      Then 操作成功
      And 文章 "POST-001" 的 comment_count 應為 6
