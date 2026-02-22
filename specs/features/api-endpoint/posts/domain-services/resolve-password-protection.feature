Feature: ResolvePasswordProtection

  Background:
    Given 系統中有以下用戶：
      | name   | role   |
      | Alice  | AUTHOR |
      | Bob    | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統驗證文章 "POST-NONEXISTENT" 的密碼保護，providedPassword "secret"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 文章未設密碼時直接允許存取

    Example: 無密碼文章直接允許存取
      Given 系統中有文章 "POST-001"，作者 "Alice"，無密碼
      When 系統驗證文章 "POST-001" 的密碼保護，providedPassword 未提供
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 提供正確密碼時允許存取

    Example: 正確密碼允許存取
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      When 系統驗證文章 "POST-001" 的密碼保護，providedPassword "secret123"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 提供錯誤密碼時操作失敗

    Example: 錯誤密碼操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      When 系統驗證文章 "POST-001" 的密碼保護，providedPassword "wrong"
      Then 操作失敗
      And 錯誤訊息應為 "incorrect password"

  Rule: 後置（狀態）- 未提供密碼時操作失敗

    Example: 密碼保護文章未提供密碼時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      When 系統驗證文章 "POST-001" 的密碼保護，providedPassword 未提供
      Then 操作失敗
      And 錯誤訊息應為 "password required"

  Rule: 後置（狀態）- 作者本人無需密碼即可存取

    Example: 作者本人可繞過密碼
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      When 系統驗證文章 "POST-001" 的密碼保護，requesterId "Alice"，requesterRole "AUTHOR"，providedPassword 未提供
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- Editor 以上無需密碼即可存取

    Example: Editor 可繞過密碼
      Given 系統中有文章 "POST-001"，作者 "Alice"，password "secret123"
      When 系統驗證文章 "POST-001" 的密碼保護，requesterId "Bob"，requesterRole "EDITOR"，providedPassword 未提供
      Then 操作成功
      And 查詢結果應允許存取
