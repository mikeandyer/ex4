Feature: ValidateCreateUserInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- username 為必填

    Example: 未提供 username 時操作失敗
      When 系統驗證建立用戶輸入，username 未提供，email "new@example.com"，password "secret123"
      Then 操作失敗
      And 錯誤訊息應為 "username is required"

  Rule: 前置（參數）- email 為必填

    Example: 未提供 email 時操作失敗
      When 系統驗證建立用戶輸入，username "newuser"，email 未提供，password "secret123"
      Then 操作失敗
      And 錯誤訊息應為 "email is required"

  Rule: 前置（參數）- password 為必填

    Example: 未提供 password 時操作失敗
      When 系統驗證建立用戶輸入，username "newuser"，email "new@example.com"，password 未提供
      Then 操作失敗
      And 錯誤訊息應為 "password is required"

  Rule: 前置（參數）- email 必須為有效 email 格式

    Example: email 格式無效時操作失敗
      When 系統驗證建立用戶輸入，username "newuser"，email "not-an-email"，password "secret123"
      Then 操作失敗
      And 錯誤訊息應為 "invalid email format"

  Rule: 前置（參數）- username 必須唯一

    Example: username 已存在時操作失敗
      Given 系統中有用戶 "USR-EXISTING"，username "existinguser"
      When 系統驗證建立用戶輸入，username "existinguser"，email "new@example.com"，password "secret123"
      Then 操作失敗
      And 錯誤訊息應為 "username already exists"

  Rule: 前置（參數）- email 必須唯一

    Example: email 已存在時操作失敗
      Given 系統中有用戶 "USR-EXISTING"，email "taken@example.com"
      When 系統驗證建立用戶輸入，username "newuser"，email "taken@example.com"，password "secret123"
      Then 操作失敗
      And 錯誤訊息應為 "email already exists"

  Rule: 前置（參數）- roles 若提供必須為系統中已註冊的有效角色

    Example: 提供無效角色時操作失敗
      When 系統驗證建立用戶輸入，username "newuser"，email "new@example.com"，password "secret123"，roles ["nonexistent_role"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid role"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有參數合法時驗證成功

    Example: 合法輸入驗證成功
      When 系統驗證建立用戶輸入，username "newuser"，email "new@example.com"，password "secret123"
      Then 操作成功

    Example: 提供有效角色的輸入驗證成功
      When 系統驗證建立用戶輸入，username "newuser"，email "new@example.com"，password "secret123"，roles ["editor"]
      Then 操作成功
