Feature: CheckDeletePermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role        |
      | Alice   | AUTHOR      |
      | Bob     | EDITOR      |
      | Charlie | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證刪除區塊修訂版本權限，requesterId 為匿名，requesterRole 為匿名，parentBlockId "BLK-001"，parentBlockAuthor "Alice"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 父區塊必須存在

    Example: 父區塊不存在時操作失敗
      When 系統驗證刪除區塊修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-NONEXISTENT"，parentBlockAuthor "Alice"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      When 系統驗證刪除區塊修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-001"，parentBlockAuthor "Alice"，revisionId "REV-NONEXISTENT"，force true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- 修訂版本的 parent 必須等於請求中的 parentBlockId

    Example: 修訂版本不歸屬於指定父區塊時操作失敗
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 系統中有區塊 "BLK-002"，作者 "Alice"
      And 區塊 "BLK-002" 有修訂版本 "REV-001"
      When 系統驗證刪除區塊修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-001"，parentBlockAuthor "Alice"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- requesterId 必須為父區塊作者且 Author 以上或 Editor 以上

    Example: Author 刪除他人區塊修訂版本失敗
      Given 系統中有區塊 "BLK-001"，作者 "Bob"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      When 系統驗證刪除區塊修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-001"，parentBlockAuthor "Bob"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除修訂版本
      Given 系統中有區塊 "BLK-001"，作者 "Charlie"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      When 系統驗證刪除區塊修訂版本權限，requesterId "Charlie"，requesterRole "CONTRIBUTOR"，parentBlockId "BLK-001"，parentBlockAuthor "Charlie"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- force 必須為 true

    Example: force 為 false 時操作失敗
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      When 系統驗證刪除區塊修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-001"，parentBlockAuthor "Alice"，revisionId "REV-001"，force false
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統驗證刪除區塊修訂版本權限，requesterId <requesterId>，requesterRole <requesterRole>，parentBlockId <parentBlockId>，parentBlockAuthor <parentBlockAuthor>，revisionId <revisionId>，force <force>
      Then 操作失敗

      Examples:
        | 缺少參數          | requesterId | requesterRole | parentBlockId | parentBlockAuthor | revisionId | force |
        | requesterId       |             | "AUTHOR"      | "BLK-001"     | "Alice"           | "REV-001"  | true  |
        | requesterRole     | "Alice"     |               | "BLK-001"     | "Alice"           | "REV-001"  | true  |
        | parentBlockId     | "Alice"     | "AUTHOR"      |               | "Alice"           | "REV-001"  | true  |
        | revisionId        | "Alice"     | "AUTHOR"      | "BLK-001"     | "Alice"           |            | true  |
        | force             | "Alice"     | "AUTHOR"      | "BLK-001"     | "Alice"           | "REV-001"  |       |

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 權限驗證成功

    Example: Author 刪除自己區塊修訂版本權限驗證成功
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      When 系統驗證刪除區塊修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentBlockId "BLK-001"，parentBlockAuthor "Alice"，revisionId "REV-001"，force true
      Then 操作成功

    Example: Editor 刪除他人區塊修訂版本權限驗證成功
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      When 系統驗證刪除區塊修訂版本權限，requesterId "Bob"，requesterRole "EDITOR"，parentBlockId "BLK-001"，parentBlockAuthor "Alice"，revisionId "REV-001"，force true
      Then 操作成功
