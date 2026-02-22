Feature: ValidateCreateTagInput

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- name 為必填不得為空字串

    Example: name 為空字串時操作失敗
      When 系統驗證建立標籤輸入，name ""
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

    Example: 未提供 name 時操作失敗
      When 系統驗證建立標籤輸入，description "A tag"
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法輸入驗證通過

    Example: 僅提供 name 時驗證成功
      When 系統驗證建立標籤輸入，name "Technology"
      Then 操作成功

    Example: 提供所有選填參數時驗證成功
      When 系統驗證建立標籤輸入，name "Technology"，slug "tech"，description "Tech related"
      Then 操作成功
