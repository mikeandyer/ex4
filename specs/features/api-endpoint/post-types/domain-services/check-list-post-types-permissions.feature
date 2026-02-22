Feature: CheckListPostTypesPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 為 edit 時 requesterId 必須為已認證用戶

    Example: 未認證用戶使用 edit context 操作失敗
      When 系統驗證查詢文章類型列表權限，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- context 為 edit 時 requesterRole 必須為 Contributor 以上

    Example: Subscriber 使用 edit context 操作失敗
      When 系統驗證查詢文章類型列表權限，requesterId "Eve"，requesterRole "SUBSCRIBER"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 下未認證用戶也可查詢

    Example: 未認證用戶以 view context 查詢成功
      When 系統驗證查詢文章類型列表權限，requesterId 為匿名，requesterRole 為匿名，context "view"
      Then 操作成功

  Rule: 後置（狀態）- embed context 下未認證用戶也可查詢

    Example: 未認證用戶以 embed context 查詢成功
      When 系統驗證查詢文章類型列表權限，requesterId 為匿名，requesterRole 為匿名，context "embed"
      Then 操作成功

  Rule: 後置（狀態）- Contributor 以上可使用 edit context

    Example: Contributor 以 edit context 查詢成功
      When 系統驗證查詢文章類型列表權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，context "edit"
      Then 操作成功

    Example: Editor 以 edit context 查詢成功
      When 系統驗證查詢文章類型列表權限，requesterId "Bob"，requesterRole "EDITOR"，context "edit"
      Then 操作成功
