Feature: CheckUpdatePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求無法更新區塊
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統驗證更新區塊權限，blockId "BLOCK-001"，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法更新區塊
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統驗證更新區塊權限，blockId "BLOCK-001"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 區塊必須存在

    Example: 區塊不存在時操作失敗
      When 系統驗證更新區塊權限，blockId "BLOCK-NONEXISTENT"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  Rule: 前置（參數）- blockId 為必要參數

    Example: 未指定 blockId 時操作失敗
      When 系統驗證更新區塊權限，blockId ""，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 具備更新區塊權限時操作成功

    Example: Editor 驗證更新權限成功
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統驗證更新區塊權限，blockId "BLOCK-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
