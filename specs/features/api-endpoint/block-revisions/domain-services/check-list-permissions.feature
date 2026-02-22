Feature: CheckListPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | AUTHOR        |
      | Bob     | EDITOR        |
      | Charlie | CONTRIBUTOR   |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證查詢區塊修訂版本列表權限，requesterId 為匿名，requesterRole 為匿名，parentBlockId "BLK-001"，parentBlockAuthor "Alice"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 父區塊必須存在

    Example: 父區塊不存在時操作失敗
      When 系統驗證查詢區塊修訂版本列表權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-NONEXISTENT"，parentBlockAuthor "Alice"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  Rule: 前置（狀態）- requesterId 必須為父區塊作者且 Author 以上或 Editor 以上

    Example: Author 查詢自己區塊的修訂版本成功
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      When 系統驗證查詢區塊修訂版本列表權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-001"，parentBlockAuthor "Alice"
      Then 操作成功

    Example: Editor 查詢他人區塊的修訂版本成功
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      When 系統驗證查詢區塊修訂版本列表權限，requesterId "Bob"，requesterRole "EDITOR"，parentBlockId "BLK-001"，parentBlockAuthor "Alice"
      Then 操作成功

    Example: Author 查詢他人區塊的修訂版本失敗
      Given 系統中有區塊 "BLK-001"，作者 "Bob"
      When 系統驗證查詢區塊修訂版本列表權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-001"，parentBlockAuthor "Bob"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢修訂版本列表
      Given 系統中有區塊 "BLK-001"，作者 "Charlie"
      When 系統驗證查詢區塊修訂版本列表權限，requesterId "Charlie"，requesterRole "CONTRIBUTOR"，parentBlockId "BLK-001"，parentBlockAuthor "Charlie"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統驗證查詢區塊修訂版本列表權限，requesterId <requesterId>，requesterRole <requesterRole>，parentBlockId <parentBlockId>，parentBlockAuthor <parentBlockAuthor>
      Then 操作失敗

      Examples:
        | 缺少參數         | requesterId | requesterRole | parentBlockId | parentBlockAuthor |
        | requesterId      |             | "AUTHOR"      | "BLK-001"     | "Alice"           |
        | requesterRole    | "Alice"     |               | "BLK-001"     | "Alice"           |
        | parentBlockId    | "Alice"     | "AUTHOR"      |               | "Alice"           |
        | parentBlockAuthor| "Alice"     | "AUTHOR"      | "BLK-001"     |                   |
