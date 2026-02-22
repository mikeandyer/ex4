Feature: ResolveListVisibility

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求無法列出區塊
      When 系統查詢區塊列表可見範圍，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法列出區塊
      When 系統查詢區塊列表可見範圍，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法列出區塊
      When 系統查詢區塊列表可見範圍，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requesterId 與 requesterRole 為必要參數

    Example: 未提供 requesterRole 時操作失敗
      When 系統查詢區塊列表可見範圍，requesterId "Alice"，requesterRole 為空
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 預設可見狀態為 PUBLISH

    Example: Editor 預設可見狀態為 publish
      When 系統查詢區塊列表可見範圍，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 可見狀態集合應包含 "publish"

  Rule: 後置（狀態）- Editor 以上可篩選所有狀態

    Example: Editor 可篩選所有狀態
      When 系統查詢區塊列表可見範圍，requesterId "Alice"，requesterRole "EDITOR"，requestedStatus "draft"
      Then 操作成功
      And 可見狀態集合應包含 "draft"
