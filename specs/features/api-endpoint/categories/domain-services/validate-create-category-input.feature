Feature: ValidateCreateCategoryInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- name 為必填

    Example: 未提供 name 時操作失敗
      When 系統驗證建立分類輸入，name 為空
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

    Example: name 為空字串時操作失敗
      When 系統驗證建立分類輸入，name ""
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  Rule: 前置（參數）- parent 若提供必須為已存在的分類 ID

    Example: parent 為不存在的分類 ID 時操作失敗
      When 系統驗證建立分類輸入，name "Child Category"，parent "CAT-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "parent category not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有參數合法時驗證通過

    Example: 合法參數驗證成功
      When 系統驗證建立分類輸入，name "Technology"
      Then 操作成功

    Example: 帶 parent 的合法參數驗證成功
      Given 系統中有分類 "CAT-PARENT"，name "Parent Category"
      When 系統驗證建立分類輸入，name "Child Category"，parent "CAT-PARENT"
      Then 操作成功
