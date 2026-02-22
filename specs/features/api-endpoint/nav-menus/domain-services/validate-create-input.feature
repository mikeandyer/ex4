Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- name 為必填且不得為空字串

    Example: 未提供 name 時操作失敗
      When 系統驗證建立導覽選單輸入，name 未提供
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

    Example: name 為空字串時操作失敗
      When 系統驗證建立導覽選單輸入，name ""
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 有效輸入驗證通過時操作成功

    Example: 有效 name 驗證成功
      When 系統驗證建立導覽選單輸入，name "主選單"
      Then 操作成功

    Example: 帶有選填欄位的有效輸入驗證成功
      When 系統驗證建立導覽選單輸入，name "主選單"，description "網站主要導覽"，auto_add true
      Then 操作成功
