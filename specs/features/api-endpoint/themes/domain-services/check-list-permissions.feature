Feature: CheckListPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證查詢佈景主題列表權限，requester_id 為匿名，requester_role 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- 若 requested_status 為 inactive 則 requester_role 必須為 Administrator

    Example: Editor 無法篩選 inactive 佈景主題
      When 系統驗證查詢佈景主題列表權限，requester_id "Bob"，requester_role "EDITOR"，requested_status "inactive"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法篩選 inactive 佈景主題
      When 系統驗證查詢佈景主題列表權限，requester_id "Eve"，requester_role "SUBSCRIBER"，requested_status "inactive"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 認證用戶不帶 status 篩選時驗證成功

    Example: Editor 不帶 status 篩選時驗證通過
      When 系統驗證查詢佈景主題列表權限，requester_id "Bob"，requester_role "EDITOR"
      Then 操作成功

    Example: Subscriber 不帶 status 篩選時驗證通過
      When 系統驗證查詢佈景主題列表權限，requester_id "Eve"，requester_role "SUBSCRIBER"
      Then 操作成功

  Rule: 後置（狀態）- Administrator 可篩選 inactive 佈景主題

    Example: Administrator 篩選 inactive 佈景主題時驗證成功
      When 系統驗證查詢佈景主題列表權限，requester_id "Alice"，requester_role "ADMINISTRATOR"，requested_status "inactive"
      Then 操作成功
