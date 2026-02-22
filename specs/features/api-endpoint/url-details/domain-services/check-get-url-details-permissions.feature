Feature: CheckGetUrlDetailsPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | CONTRIBUTOR   |
      | Bob   | EDITOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證擷取網址詳細資訊權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Contributor 以上

    Example: Subscriber 無法擷取網址詳細資訊
      When 系統驗證擷取網址詳細資訊權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Contributor 以上角色驗證權限成功

    Example: Contributor 驗證擷取網址詳細資訊權限成功
      When 系統驗證擷取網址詳細資訊權限，requesterId "Alice"，requesterRole "CONTRIBUTOR"
      Then 操作成功

    Example: Editor 驗證擷取網址詳細資訊權限成功
      When 系統驗證擷取網址詳細資訊權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
