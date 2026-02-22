Feature: ValidateUpdateCategoryInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 分類必須存在

    Example: 分類不存在時操作失敗
      When 系統驗證更新分類輸入，categoryId "CAT-NONEXISTENT"，name "Updated"
      Then 操作失敗

  Rule: 前置（參數）- name 若提供不可為空字串

    Example: name 為空字串時操作失敗
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證更新分類輸入，categoryId "CAT-001"，name ""
      Then 操作失敗

  Rule: 前置（參數）- parent 不可為分類自身的 ID

    Example: parent 為自身 ID 時操作失敗
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證更新分類輸入，categoryId "CAT-001"，parent "CAT-001"
      Then 操作失敗
      And 錯誤訊息應為 "category cannot be its own parent"

  Rule: 前置（參數）- parent 若提供必須為已存在的分類 ID 或 0

    Example: parent 為不存在的分類 ID 時操作失敗
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證更新分類輸入，categoryId "CAT-001"，parent "CAT-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "parent category not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法參數驗證通過

    Example: 更新 name 驗證成功
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統驗證更新分類輸入，categoryId "CAT-001"，name "Tech"
      Then 操作成功

    Example: parent 設為 0 驗證成功
      Given 系統中有分類 "CAT-001"，name "Technology"，parent "CAT-PARENT"
      When 系統驗證更新分類輸入，categoryId "CAT-001"，parent 0
      Then 操作成功
