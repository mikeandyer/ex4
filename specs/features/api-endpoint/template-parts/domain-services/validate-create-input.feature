Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 系統中不得存在相同 {theme}//{slug} 的模板組件

    Example: 相同識別碼的模板組件已存在時操作失敗
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"
      When 系統驗證建立模板組件輸入，slug "header"，area "header"
      Then 操作失敗
      And 錯誤訊息應為 "template part already exists"

  Rule: 前置（參數）- slug 為必填且不可為空字串

    Example: 未提供 slug 時操作失敗
      When 系統驗證建立模板組件輸入，slug ""，area "header"
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

  Rule: 前置（參數）- area 為必填

    Example: 未提供 area 時操作失敗
      When 系統驗證建立模板組件輸入，slug "custom-header"，area ""
      Then 操作失敗
      And 錯誤訊息應為 "area is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有輸入合法時驗證成功

    Example: slug 與 area 皆合法時驗證通過
      When 系統驗證建立模板組件輸入，slug "custom-header"，area "header"
      Then 操作成功
