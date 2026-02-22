Feature: CheckListPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
      | Bob   | EDITOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證查詢外掛列表權限，requesterId 為匿名，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法查詢外掛列表
      When 系統驗證查詢外掛列表權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢外掛列表
      When 系統驗證查詢外掛列表權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 前置（參數）- requesterRole 為 Administrator 時驗證通過

    Example: Administrator 驗證查詢外掛列表權限成功
      When 系統驗證查詢外掛列表權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
