Feature: ValidateUpdateUserInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統驗證更新用戶輸入，targetUserId "USR-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  Rule: 前置（參數）- username 為不可變更欄位

    Example: 嘗試變更 username 時操作失敗
      Given 系統中有用戶 "USR-001"，username "oldname"
      When 系統驗證更新用戶輸入，targetUserId "USR-001"，username "newname"
      Then 操作失敗
      And 錯誤訊息應為 "username cannot be changed"

  Rule: 前置（參數）- email 若提供必須為有效 email 格式

    Example: 無效 email 格式時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證更新用戶輸入，targetUserId "USR-001"，email "not-an-email"
      Then 操作失敗
      And 錯誤訊息應為 "invalid email format"

  Rule: 前置（參數）- email 若提供不得與其他用戶重複

    Example: email 已被其他用戶使用時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      And 系統中有用戶 "USR-OTHER"，email "taken@example.com"
      When 系統驗證更新用戶輸入，targetUserId "USR-001"，email "taken@example.com"
      Then 操作失敗
      And 錯誤訊息應為 "email already exists"

  Rule: 前置（參數）- roles 若提供必須為系統中已註冊的有效角色

    Example: 無效角色時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證更新用戶輸入，targetUserId "USR-001"，roles ["nonexistent_role"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid role"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法輸入驗證成功

    Example: 提供有效 email 驗證成功
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證更新用戶輸入，targetUserId "USR-001"，email "newemail@example.com"
      Then 操作成功

    Example: 提供有效角色驗證成功
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證更新用戶輸入，targetUserId "USR-001"，roles ["editor"]
      Then 操作成功
