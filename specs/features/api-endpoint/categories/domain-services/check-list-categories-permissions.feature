Feature: CheckListCategoriesPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 為 edit 時 requester_id 必須為已認證用戶

    Example: edit context 匿名用戶操作失敗
      When 系統驗證列出分類權限，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- context 為 edit 時 requester_role 必須為 Editor 以上

    Example: edit context Author 操作失敗
      When 系統驗證列出分類權限，requesterId "Bob"，requesterRole "AUTHOR"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 為公開存取無需認證

    Example: 匿名用戶可以 view context 列出分類
      When 系統驗證列出分類權限，requesterId 為匿名，requesterRole 為匿名，context "view"
      Then 操作成功

  Rule: 後置（狀態）- embed context 為公開存取無需認證

    Example: 匿名用戶可以 embed context 列出分類
      When 系統驗證列出分類權限，requesterId 為匿名，requesterRole 為匿名，context "embed"
      Then 操作成功
