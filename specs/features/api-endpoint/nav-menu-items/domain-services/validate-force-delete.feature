Feature: ValidateForceDelete

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- force 必須為 true

    Example: force 為 false 時操作失敗
      When 系統驗證刪除選單項目的 force 參數，force false
      Then 操作失敗
      And 錯誤訊息應為 "menu items do not support trashing"

    Example: 未提供 force 時操作失敗
      When 系統驗證刪除選單項目的 force 參數，force 未提供
      Then 操作失敗
      And 錯誤訊息應為 "menu items do not support trashing"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- force 為 true 時操作成功

    Example: force 為 true 時驗證成功
      When 系統驗證刪除選單項目的 force 參數，force true
      Then 操作成功
