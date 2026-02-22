Feature: ForceDeleteBlock

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 區塊必須存在

    Example: 區塊不存在時操作失敗
      When 系統永久刪除區塊 "BLOCK-NONEXISTENT"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求無法永久刪除區塊
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統永久刪除區塊 "BLOCK-001"，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法永久刪除區塊
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統永久刪除區塊 "BLOCK-001"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- blockId 為必要參數

    Example: 未指定 blockId 時操作失敗
      When 系統永久刪除區塊 ""，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 區塊應從資料庫中永久移除

    Example: 永久刪除區塊
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統永久刪除區塊 "BLOCK-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功

  Rule: 後置（狀態）- 區塊的所有中繼資料應一併移除

    Example: 刪除區塊時中繼資料一併移除
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      And 區塊 "BLOCK-001" 有中繼資料 "custom_key" 值為 "custom_value"
      When 系統永久刪除區塊 "BLOCK-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 區塊 "BLOCK-001" 的中繼資料應為空

  Rule: 後置（狀態）- 可永久刪除任何狀態的區塊

    Example: 永久刪除 TRASH 狀態的區塊
      Given 系統中有區塊 "BLOCK-001"，status "trash"，作者 "Alice"
      When 系統永久刪除區塊 "BLOCK-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功

    Example: 永久刪除 DRAFT 狀態的區塊
      Given 系統中有區塊 "BLOCK-001"，status "draft"，作者 "Alice"
      When 系統永久刪除區塊 "BLOCK-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功

  Rule: 後置（狀態）- 刪除後以相同 ID 查詢應失敗

    Example: 刪除後查詢該區塊應失敗
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統永久刪除區塊 "BLOCK-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢區塊 "BLOCK-001" 應失敗，錯誤訊息為 "block not found"
