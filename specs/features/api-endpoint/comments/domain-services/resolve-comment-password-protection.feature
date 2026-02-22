Feature: ResolveCommentPasswordProtection

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 留言必須存在

    Example: 留言不存在時操作失敗
      When 系統驗證留言 "COMMENT-NONEXISTENT" 的密碼保護，providedPassword "secret"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  Rule: 前置（參數）- comment_id 為必要參數

    Example: 未指定 comment_id 時操作失敗
      When 系統驗證留言 "" 的密碼保護，providedPassword "secret"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 文章未設密碼時直接允許存取

    Example: 無密碼保護的文章留言直接允許存取
      Given 系統中有文章 "POST-001"，作者 "Alice"，password 為空
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統驗證留言 "COMMENT-001" 的密碼保護，providedPassword 為空，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 提供正確密碼時允許存取

    Example: 正確密碼允許存取留言
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統驗證留言 "COMMENT-001" 的密碼保護，providedPassword "secret123"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 提供錯誤密碼時操作失敗

    Example: 錯誤密碼存取留言失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統驗證留言 "COMMENT-001" 的密碼保護，providedPassword "wrong_password"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "incorrect password"

  Rule: 後置（狀態）- 未提供密碼時操作失敗

    Example: 未提供密碼存取留言失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統驗證留言 "COMMENT-001" 的密碼保護，providedPassword 為空，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "password required"

  Rule: 後置（狀態）- Editor 以上無需密碼即可存取密碼保護文章的留言

    Example: Editor 無需密碼即可存取
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統驗證留言 "COMMENT-001" 的密碼保護，providedPassword 為空，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取
