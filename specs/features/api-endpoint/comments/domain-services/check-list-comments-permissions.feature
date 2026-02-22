Feature: CheckListCommentsPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 篩選非 approve 狀態時 requesterRole 必須為 Editor 以上

    Example: Author 篩選 hold 狀態時操作失敗
      When 系統驗證列出留言權限，requesterId "Bob"，requesterRole "AUTHOR"，requestedStatus "hold"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: 匿名用戶篩選 spam 狀態時操作失敗
      When 系統驗證列出留言權限，requesterId 為匿名，requesterRole 為匿名，requestedStatus "spam"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- 篩選 author_email 時 requesterRole 必須為 Editor 以上

    Example: Author 篩選 author_email 時操作失敗
      When 系統驗證列出留言權限，requesterId "Bob"，requesterRole "AUTHOR"，author_email "user@example.com"
      Then 操作失敗

  Rule: 前置（參數）- context 為 edit 時 requester_id 必須為已認證用戶

    Example: edit context 匿名用戶操作失敗
      When 系統驗證列出留言權限，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- context 為 edit 時 requester_role 必須為 Editor 以上

    Example: edit context Author 操作失敗
      When 系統驗證列出留言權限，requesterId "Bob"，requesterRole "AUTHOR"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 未認證用戶僅可列出 status 為 approve 的留言

    Example: 匿名用戶列出 approve 留言成功
      When 系統驗證列出留言權限，requesterId 為匿名，requesterRole 為匿名，requestedStatus "approve"
      Then 操作成功

  Rule: 後置（狀態）- Editor 可篩選非 approve 狀態的留言

    Example: Editor 篩選 hold 狀態成功
      When 系統驗證列出留言權限，requesterId "Alice"，requesterRole "EDITOR"，requestedStatus "hold"
      Then 操作成功
