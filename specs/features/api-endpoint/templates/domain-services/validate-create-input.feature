Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 系統中不得存在相同 {theme}//{slug} 的範本

    Example: 相同識別碼的範本已存在時操作失敗
      Given 系統中有範本 "TPL-001"，id "mytheme//index"
      When 系統驗證建立範本輸入，slug "index"
      Then 操作失敗
      And 錯誤訊息應為 "template already exists"

  Rule: 前置（參數）- slug 為必填且不可為空字串

    Example: 未提供 slug 時操作失敗
      When 系統驗證建立範本輸入，slug ""
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有輸入合法時驗證成功

    Example: slug 合法時驗證通過
      When 系統驗證建立範本輸入，slug "custom-page"
      Then 操作成功
