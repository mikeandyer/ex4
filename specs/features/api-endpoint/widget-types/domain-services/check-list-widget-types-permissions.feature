Feature: CheckListWidgetTypesPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證列出小工具類型權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法列出小工具類型
      When 系統驗證列出小工具類型權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法列出小工具類型
      When 系統驗證列出小工具類型權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 驗證權限成功

    Example: Administrator 驗證列出小工具類型權限成功
      When 系統驗證列出小工具類型權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
