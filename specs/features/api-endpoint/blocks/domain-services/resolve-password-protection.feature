Feature: ResolvePasswordProtection

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | EDITOR     |
      | Bob   | AUTHOR     |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 區塊必須存在

    Example: 區塊不存在時操作失敗
      When 系統驗證區塊 "BLOCK-NONEXISTENT" 的密碼保護，providedPassword "secret"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  Rule: 前置（參數）- blockId 為必要參數

    Example: 未指定 blockId 時操作失敗
      When 系統驗證區塊 "" 的密碼保護，providedPassword "secret"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 區塊未設密碼時直接允許存取

    Example: 無密碼保護的區塊直接允許存取
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"，password 為空
      When 系統驗證區塊 "BLOCK-001" 的密碼保護，providedPassword 為空，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 提供正確密碼時允許存取

    Example: 正確密碼允許存取
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"，password "secret123"
      When 系統驗證區塊 "BLOCK-001" 的密碼保護，providedPassword "secret123"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- Editor 以上無需密碼即可存取

    Example: Editor 無需密碼即可存取密碼保護區塊
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"，password "secret123"
      When 系統驗證區塊 "BLOCK-001" 的密碼保護，providedPassword 為空，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 密碼保護區塊的 content.protected 應為 true

    Example: 密碼保護區塊標記為 protected
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"，password "secret123"
      When 系統驗證區塊 "BLOCK-001" 的密碼保護，providedPassword "secret123"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果的 content.protected 應為 true
