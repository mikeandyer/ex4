Feature: CheckCreateCategoryPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Dave  | CONTRIBUTOR   |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證建立分類權限，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Editor 以上

    Example: Author 無法建立分類
      When 系統驗證建立分類權限，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立分類
      When 系統驗證建立分類權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立分類
      When 系統驗證建立分類權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requesterId 與 requesterRole 為必要參數

    Example: 未提供 requesterRole 時操作失敗
      When 系統驗證建立分類權限，requesterId "Alice"，requesterRole 為空
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 具備建立分類權限時操作成功

    Example: Editor 驗證建立分類權限成功
      When 系統驗證建立分類權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
