Feature: ResolveCommentAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 留言必須存在

    Example: 留言不存在時操作失敗
      When 系統查詢留言 "COMMENT-NONEXISTENT" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  Rule: 前置（參數）- context 為 edit 時 requester_id 必須為已認證用戶

    Example: edit context 匿名用戶存取失敗
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- context 為 edit 時 requester_role 必須為 Editor 以上

    Example: edit context Author 存取失敗
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId "Bob"，requesterRole "AUTHOR"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- status 為 approve 且文章為 publish 時任何人可存取

    Example: 已核准留言匿名用戶可存取
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名，context "view"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 hold 時僅 Editor 以上可存取

    Example: 待審核留言 Editor 可存取
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "hold"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"，context "view"
      Then 操作成功
      And 查詢結果應允許存取

    Example: 待審核留言匿名用戶不可存取
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "hold"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  Rule: 後置（狀態）- status 為 spam 時僅 Editor 以上可存取

    Example: 垃圾留言 Editor 可存取
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "spam"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"，context "view"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 trash 時僅 Editor 以上可存取

    Example: 回收桶留言 Editor 可存取
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "trash"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"，context "view"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 無權存取的非核准留言操作失敗顯示為不存在

    Example: Author 存取 spam 留言顯示為不存在
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "spam"
      When 系統查詢留言 "COMMENT-001" 的存取權限，requesterId "Bob"，requesterRole "AUTHOR"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"
