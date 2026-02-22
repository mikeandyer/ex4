Feature: ResolvePasswordProtection

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統驗證頁面 "PAGE-NONEXISTENT" 的密碼保護，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（參數）- provided_password 為選填

    Example: 提供正確密碼時允許存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，password "secret123"
      When 系統驗證頁面 "PAGE-001" 的密碼保護，providedPassword "secret123"，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果應允許存取

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 頁面未設密碼時直接允許存取

    Example: 無密碼保護的頁面直接允許
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，password ""
      When 系統驗證頁面 "PAGE-001" 的密碼保護，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 提供正確密碼時允許存取

    Example: 正確密碼允許存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，password "secret123"
      When 系統驗證頁面 "PAGE-001" 的密碼保護，providedPassword "secret123"，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 提供錯誤密碼時操作失敗

    Example: 錯誤密碼被拒絕
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，password "secret123"
      When 系統驗證頁面 "PAGE-001" 的密碼保護，providedPassword "wrongpass"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "incorrect password"

  Rule: 後置（狀態）- 未提供密碼時操作失敗

    Example: 未提供密碼被拒絕
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，password "secret123"
      When 系統驗證頁面 "PAGE-001" 的密碼保護，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "password required"

  Rule: 後置（狀態）- 作者本人無需密碼即可存取

    Example: 作者本人繞過密碼
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，password "secret123"
      When 系統驗證頁面 "PAGE-001" 的密碼保護，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- Editor 以上無需密碼即可存取

    Example: Editor 繞過密碼
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，password "secret123"
      When 系統驗證頁面 "PAGE-001" 的密碼保護，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取
