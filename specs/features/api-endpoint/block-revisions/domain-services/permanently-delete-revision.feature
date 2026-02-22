Feature: PermanentlyDeleteRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      When 系統永久刪除區塊修訂版本，parentBlockId "BLK-001"，revisionId "REV-NONEXISTENT"
      Then 操作失敗

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統永久刪除區塊修訂版本，parentBlockId <parentBlockId>，revisionId <revisionId>
      Then 操作失敗

      Examples:
        | 缺少參數      | parentBlockId | revisionId |
        | parentBlockId |               | "REV-001"  |
        | revisionId    | "BLK-001"     |            |

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 指定的修訂版本記錄應從資料庫中永久移除

    Example: 修訂版本永久刪除成功
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title        |
        | REV-1 | Revision One |
        | REV-2 | Revision Two |
      When 系統永久刪除區塊修訂版本，parentBlockId "BLK-001"，revisionId "REV-1"
      Then 操作成功
      And 修訂版本 "REV-1" 應不存在
      And 區塊 "BLK-001" 的修訂版本數量應為 1

  Rule: 後置（狀態）- 修訂版本關聯的中繼資料應一併刪除

    Example: 修訂版本中繼資料一併刪除
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      And 修訂版本 "REV-001" 有中繼資料 "meta_key" 值為 "meta_value"
      When 系統永久刪除區塊修訂版本，parentBlockId "BLK-001"，revisionId "REV-001"
      Then 操作成功
      And 修訂版本 "REV-001" 的中繼資料應不存在

  Rule: 後置（狀態）- 父區塊完全不受影響

    Example: 刪除修訂版本後父區塊不變
      Given 系統中有區塊 "BLK-001"，作者 "Alice"，title "Block Title"，content "Block Content"，status "publish"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      When 系統永久刪除區塊修訂版本，parentBlockId "BLK-001"，revisionId "REV-001"
      Then 操作成功
      And 區塊 "BLK-001" 的 title 應為 "Block Title"
      And 區塊 "BLK-001" 的 content 應為 "Block Content"
      And 區塊 "BLK-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- 刪除後以相同 ID 查詢應視為資源不存在

    Example: 刪除後查詢已刪除的修訂版本失敗
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      When 系統永久刪除區塊修訂版本，parentBlockId "BLK-001"，revisionId "REV-001"
      Then 操作成功
      And 修訂版本 "REV-001" 應不存在

  Rule: 後置（狀態）- 回傳被刪除的修訂版本資訊

    Example: 回傳被刪除修訂版本的 id 與 parent
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"
      When 系統永久刪除區塊修訂版本，parentBlockId "BLK-001"，revisionId "REV-001"
      Then 操作成功
      And 回傳結果的 id 應為 "REV-001"
      And 回傳結果的 parent 應為 "BLK-001"
