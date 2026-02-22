Feature: CheckUpdateCategoryPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求無法更新分類
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證更新分類權限，categoryId "CAT-001"，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Editor 以上

    Example: Author 無法更新分類
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證更新分類權限，categoryId "CAT-001"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 分類必須存在

    Example: 分類不存在時操作失敗
      When 系統驗證更新分類權限，categoryId "CAT-NONEXISTENT"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "category not found"

  Rule: 前置（參數）- categoryId 為必要參數

    Example: 未指定 categoryId 時操作失敗
      When 系統驗證更新分類權限，categoryId ""，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 具備更新分類權限時操作成功

    Example: Editor 驗證更新分類權限成功
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證更新分類權限，categoryId "CAT-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
