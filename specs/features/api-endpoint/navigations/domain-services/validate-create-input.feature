Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- title 為必填

    Example: 未提供 title 時操作失敗
      When 系統驗證建立導航輸入，title 未提供
      Then 操作失敗
      And 錯誤訊息應為 "title is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 提供有效 title 時驗證通過

    Example: 提供 title 時驗證成功
      When 系統驗證建立導航輸入，title "Main Navigation"
      Then 操作成功
