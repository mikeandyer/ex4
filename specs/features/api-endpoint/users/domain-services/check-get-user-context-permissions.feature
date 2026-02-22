Feature: CheckGetUserContextPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | AUTHOR        |
      | Bob     | ADMINISTRATOR |
      | Charlie | EDITOR        |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: context 為無效值時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證用戶 "USR-001" 的 context 權限，requesterId "Bob"，requesterRole "ADMINISTRATOR"，context "invalid"
      Then 操作失敗

  Rule: 前置（參數）- edit context 查看他人需 Administrator

    Example: Editor 使用 edit context 查看他人操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證用戶 "USR-001" 的 context 權限，requesterId "Charlie"，requesterRole "EDITOR"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- edit context 必須為已認證用戶

    Example: 匿名用戶使用 edit context 操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證用戶 "USR-001" 的 context 權限，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 任何人皆可使用

    Example: 匿名用戶使用 view context 成功
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證用戶 "USR-001" 的 context 權限，requesterId 為匿名，requesterRole 為匿名，context "view"
      Then 操作成功

  Rule: 後置（狀態）- edit context 查看自己任何已認證用戶皆可

    Example: Author 使用 edit context 查看自己成功
      Given 系統中有用戶 "USR-ALICE"，username "alice"
      When 系統驗證用戶 "USR-ALICE" 的 context 權限，requesterId "Alice"，requesterRole "AUTHOR"，context "edit"
      Then 操作成功

  Rule: 後置（狀態）- Administrator 使用 edit context 查看他人成功

    Example: Administrator 使用 edit context 查看他人成功
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統驗證用戶 "USR-001" 的 context 權限，requesterId "Bob"，requesterRole "ADMINISTRATOR"，context "edit"
      Then 操作成功
