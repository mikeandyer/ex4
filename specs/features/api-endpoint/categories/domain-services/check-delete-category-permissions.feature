Feature: CheckDeleteCategoryPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求無法刪除分類
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證刪除分類權限，categoryId "CAT-001"，requesterId 為匿名，requesterRole "EDITOR"，force true
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Editor 以上

    Example: Author 無法刪除分類
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證刪除分類權限，categoryId "CAT-001"，requesterId "Bob"，requesterRole "AUTHOR"，force true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 分類必須存在

    Example: 分類不存在時操作失敗
      When 系統驗證刪除分類權限，categoryId "CAT-NONEXISTENT"，requesterId "Alice"，requesterRole "EDITOR"，force true
      Then 操作失敗
      And 錯誤訊息應為 "category not found"

  Rule: 前置（參數）- force 必須為 true

    Example: force 未設為 true 時操作失敗
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證刪除分類權限，categoryId "CAT-001"，requesterId "Alice"，requesterRole "EDITOR"，force false
      Then 操作失敗
      And 錯誤訊息應為 "categories do not support trashing"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 以 force=true 驗證刪除權限成功

    Example: Editor 驗證刪除分類權限成功
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證刪除分類權限，categoryId "CAT-001"，requesterId "Alice"，requesterRole "EDITOR"，force true
      Then 操作成功
