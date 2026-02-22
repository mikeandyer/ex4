Feature: CheckCreateTagPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role       |
      | Alice   | AUTHOR     |
      | Bob     | EDITOR     |
      | Charlie | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證建立標籤權限，requester_id 為匿名，requester_role 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Editor 以上

    Example: Author 無法建立標籤
      When 系統驗證建立標籤權限，requester_id "Alice"，requester_role "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立標籤
      When 系統驗證建立標籤權限，requester_id "Charlie"，requester_role "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requester_id 與 requester_role 為必要輸入

    Example: Editor 驗證建立標籤權限成功
      When 系統驗證建立標籤權限，requester_id "Bob"，requester_role "EDITOR"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 以上具備建立標籤權限時操作成功

    Example: Editor 驗證成功
      When 系統驗證建立標籤權限，requester_id "Bob"，requester_role "EDITOR"
      Then 操作成功
