Feature: CheckUpdateUserPermissions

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
      When 系統驗證更新用戶權限，targetUserId "USR-001"，requesterId 為匿名，requesterRole 為匿名，isMeEndpoint false
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統驗證更新用戶權限，targetUserId "USR-NONEXISTENT"，requesterId "Alice"，requesterRole "ADMINISTRATOR"，isMeEndpoint false
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  Rule: 前置（狀態）- 更新他人時 requesterRole 必須為 Administrator

    Example: Editor 更新他人操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證更新用戶權限，targetUserId "USR-001"，requesterId "Bob"，requesterRole "EDITOR"，isMeEndpoint false
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- 提供 requested_roles 時 requesterRole 必須為 Administrator

    Example: Editor 嘗試變更角色操作失敗
      Given 系統中有用戶 "USR-BOB"，username "bob"
      When 系統驗證更新用戶權限，targetUserId "USR-BOB"，requesterId "Bob"，requesterRole "EDITOR"，isMeEndpoint true，requestedRoles ["administrator"]
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- 非 Administrator 不得變更自己的角色

    Example: Author 變更自己角色操作失敗
      Given 系統中有用戶 "USR-CHARLIE"，username "charlie"
      When 系統驗證更新用戶權限，targetUserId "USR-CHARLIE"，requesterId "Charlie"，requesterRole "AUTHOR"，isMeEndpoint true，requestedRoles ["editor"]
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 更新自己時任何已認證用戶皆可

    Example: Author 更新自己成功
      Given 系統中有用戶 "USR-CHARLIE"，username "charlie"
      When 系統驗證更新用戶權限，targetUserId "USR-CHARLIE"，requesterId "Charlie"，requesterRole "AUTHOR"，isMeEndpoint false
      Then 操作成功

  Rule: 後置（狀態）- Administrator 更新他人成功

    Example: Administrator 更新他人成功
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證更新用戶權限，targetUserId "USR-001"，requesterId "Alice"，requesterRole "ADMINISTRATOR"，isMeEndpoint false
      Then 操作成功

  Rule: 後置（狀態）- Administrator 變更角色成功

    Example: Administrator 變更他人角色成功
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證更新用戶權限，targetUserId "USR-001"，requesterId "Alice"，requesterRole "ADMINISTRATOR"，isMeEndpoint false，requestedRoles ["editor"]
      Then 操作成功
