Feature: CheckDeleteUserPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | AUTHOR        |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證刪除用戶權限，targetUserId "USR-001"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法刪除用戶
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證刪除用戶權限，targetUserId "USR-001"，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統驗證刪除用戶權限，targetUserId "USR-NONEXISTENT"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  Rule: 前置（狀態）- 不可刪除自己

    Example: Administrator 刪除自己操作失敗
      Given 系統中有用戶 "USR-ALICE"，username "alice"
      When 系統驗證刪除用戶權限，targetUserId "USR-ALICE"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "cannot delete self"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 刪除他人驗證成功

    Example: Administrator 刪除他人成功
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證刪除用戶權限，targetUserId "USR-001"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
