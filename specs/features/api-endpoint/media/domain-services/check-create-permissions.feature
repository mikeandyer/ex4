Feature: CheckCreatePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證上傳媒體權限，requesterId 為匿名，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Author 以上

    Example: Contributor 無法上傳媒體
      When 系統驗證上傳媒體權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法上傳媒體
      When 系統驗證上傳媒體權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- 若指定 post 則該文章必須存在

    Example: 附加到不存在的文章時操作失敗
      When 系統驗證上傳媒體權限，requesterId "Alice"，requesterRole "AUTHOR"，post "POST-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（參數）- 若指定 author 不等於 requesterId 則 requesterRole 必須為 Editor 以上

    Example: Author 無法指定他人為上傳者
      When 系統驗證上傳媒體權限，requesterId "Alice"，requesterRole "AUTHOR"，author "Bob"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Author 驗證上傳媒體權限時操作成功

    Example: Author 驗證上傳媒體權限成功
      When 系統驗證上傳媒體權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

  Rule: 後置（狀態）- Editor 指定他人為上傳者時操作成功

    Example: Editor 指定 Author 為上傳者成功
      When 系統驗證上傳媒體權限，requesterId "Bob"，requesterRole "EDITOR"，author "Alice"
      Then 操作成功
