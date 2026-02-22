Feature: CheckListRevisionPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | AUTHOR        |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證查詢模板組件修訂版本列表權限，requester_id 為匿名，requester_role 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Administrator

    Example: Editor 無法查詢模板組件修訂版本列表
      When 系統驗證查詢模板組件修訂版本列表權限，requester_id "Bob"，requester_role "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢模板組件修訂版本列表
      When 系統驗證查詢模板組件修訂版本列表權限，requester_id "Charlie"，requester_role "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢模板組件修訂版本列表
      When 系統驗證查詢模板組件修訂版本列表權限，requester_id "Eve"，requester_role "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 驗證查詢權限成功

    Example: Administrator 驗證查詢模板組件修訂版本列表權限成功
      When 系統驗證查詢模板組件修訂版本列表權限，requester_id "Alice"，requester_role "ADMINISTRATOR"
      Then 操作成功
