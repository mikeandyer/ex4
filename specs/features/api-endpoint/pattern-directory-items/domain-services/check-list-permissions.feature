Feature: CheckListPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證搜尋佈景模式目錄權限，requesterId 為匿名，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Contributor 以上

    Example: Subscriber 無法搜尋佈景模式目錄
      When 系統驗證搜尋佈景模式目錄權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requesterRole 為 Contributor 以上才可搜尋

    Example: Subscriber 角色不足以搜尋佈景模式目錄
      When 系統驗證搜尋佈景模式目錄權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Contributor 具備搜尋佈景模式目錄權限時操作成功

    Example: Contributor 驗證搜尋佈景模式目錄權限成功
      When 系統驗證搜尋佈景模式目錄權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作成功

  Rule: 後置（狀態）- Author 具備搜尋佈景模式目錄權限時操作成功

    Example: Author 驗證搜尋佈景模式目錄權限成功
      When 系統驗證搜尋佈景模式目錄權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

  Rule: 後置（狀態）- Editor 具備搜尋佈景模式目錄權限時操作成功

    Example: Editor 驗證搜尋佈景模式目錄權限成功
      When 系統驗證搜尋佈景模式目錄權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
