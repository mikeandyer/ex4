Feature: CheckCreatePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | EDITOR     |
      | Bob   | AUTHOR     |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證建立導航權限，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法建立導航
      When 系統驗證建立導航權限，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立導航
      When 系統驗證建立導航權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requesterRole 須為 Editor 以上才能建立導航

    Example: Author 角色不足以建立導航
      When 系統驗證建立導航權限，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 具備建立導航權限時操作成功

    Example: Editor 驗證建立導航權限成功
      When 系統驗證建立導航權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
