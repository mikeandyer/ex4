Feature: CheckSettingsWritePermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證更新設定權限，requester_id 為匿名，requester_role 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Administrator

    Example: Editor 無法更新設定
      When 系統驗證更新設定權限，requester_id "Bob"，requester_role "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新設定
      When 系統驗證更新設定權限，requester_id "Charlie"，requester_role "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requester_id 與 requester_role 為必要輸入

    Example: Administrator 驗證更新設定權限成功
      When 系統驗證更新設定權限，requester_id "Alice"，requester_role "ADMINISTRATOR"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 具備更新設定權限時操作成功

    Example: Administrator 驗證成功
      When 系統驗證更新設定權限，requester_id "Alice"，requester_role "ADMINISTRATOR"
      Then 操作成功
