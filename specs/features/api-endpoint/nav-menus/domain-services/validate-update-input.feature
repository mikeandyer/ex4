Feature: ValidateUpdateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導覽選單必須存在

    Example: 導覽選單不存在時操作失敗
      When 系統驗證更新導覽選單 "MENU-NONEXISTENT" 的輸入，name "新名稱"
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  Rule: 前置（參數）- 所有欄位皆為選填

    Example: 僅提供 name 時操作成功
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統驗證更新導覽選單 "MENU-001" 的輸入，name "新主選單"
      Then 操作成功

    Example: 僅提供 description 時操作成功
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統驗證更新導覽選單 "MENU-001" 的輸入，description "更新的描述"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 有效輸入驗證通過時操作成功

    Example: 有效輸入驗證成功
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統驗證更新導覽選單 "MENU-001" 的輸入，name "新主選單"，description "新描述"
      Then 操作成功
