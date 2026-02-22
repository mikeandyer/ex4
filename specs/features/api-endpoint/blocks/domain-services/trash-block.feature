Feature: TrashBlock

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 區塊必須存在

    Example: 區塊不存在時操作失敗
      When 系統對區塊 "BLOCK-NONEXISTENT" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求無法刪除區塊
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統對區塊 "BLOCK-001" 移至回收桶，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法刪除區塊
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統對區塊 "BLOCK-001" 移至回收桶，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- blockId 為必要參數

    Example: 未指定 blockId 時操作失敗
      When 系統對區塊 "" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 區塊狀態應變更為 TRASH

    Example: 從 PUBLISH 狀態移至回收桶
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統對區塊 "BLOCK-001" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 status 應為 "trash"

    Example: 從 DRAFT 狀態移至回收桶
      Given 系統中有區塊 "BLOCK-001"，status "draft"，作者 "Alice"
      When 系統對區塊 "BLOCK-001" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 status 應為 "trash"

  Rule: 後置（狀態）- 原始狀態應被記錄以供日後還原

    Example: 從 publish 移至回收桶後原始狀態被記錄
      Given 系統中有區塊 "BLOCK-001"，status "publish"，作者 "Alice"
      When 系統對區塊 "BLOCK-001" 移至回收桶，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 status 應為 "trash"
      And 區塊 "BLOCK-001" 的原始狀態應為 "publish"

  Rule: 後置（狀態）- 回收桶中的區塊仍可被 Editor 以上查詢

    Example: Editor 可查詢回收桶中的區塊
      Given 系統中有區塊 "BLOCK-001"，status "trash"，作者 "Alice"
      When 系統查詢區塊 "BLOCK-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取
