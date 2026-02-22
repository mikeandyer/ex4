Feature: CheckGetRevisionPermissions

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
      When 系統驗證取得模板組件修訂版本權限，requester_id 為匿名，requester_role 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Administrator

    Example: Editor 無法取得模板組件修訂版本
      When 系統驗證取得模板組件修訂版本權限，requester_id "Bob"，requester_role "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法取得模板組件修訂版本
      When 系統驗證取得模板組件修訂版本權限，requester_id "Eve"，requester_role "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 驗證取得權限成功

    Example: Administrator 驗證取得模板組件修訂版本權限成功
      When 系統驗證取得模板組件修訂版本權限，requester_id "Alice"，requester_role "ADMINISTRATOR"
      Then 操作成功
