Feature: ResolveBlockAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Dave  | CONTRIBUTOR   |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 區塊必須存在

    Example: 區塊不存在時操作失敗
      When 系統查詢區塊 "BLOCK-NONEXISTENT" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  Rule: 前置（參數）- blockId 為必要參數

    Example: 未指定 blockId 時操作失敗
      When 系統查詢區塊 "" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 未認證用戶無法存取任何狀態的區塊

    Example: 未認證用戶存取 publish 區塊失敗
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 後置（狀態）- Subscriber 無法存取區塊

    Example: Subscriber 存取區塊失敗
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（狀態）- Contributor 無法存取區塊

    Example: Contributor 存取區塊失敗
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（狀態）- Author 無法存取區塊

    Example: Author 存取區塊失敗
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（狀態）- Editor 以上可存取所有狀態的區塊

    Example: Editor 存取 publish 區塊成功
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: Editor 存取 draft 區塊成功
      Given 系統中有區塊 "BLOCK-001"，status "draft"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: Editor 存取 pending 區塊成功
      Given 系統中有區塊 "BLOCK-001"，status "pending"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: Editor 存取 private 區塊成功
      Given 系統中有區塊 "BLOCK-001"，status "private"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: Editor 存取 trash 區塊成功
      Given 系統中有區塊 "BLOCK-001"，status "trash"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: Editor 存取 future 區塊成功
      Given 系統中有區塊 "BLOCK-001"，status "future"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取
