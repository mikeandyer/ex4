Feature: ApplyRevisionQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統對選單項目 "MENUITEM-001" 的修訂版本套用查詢條件，page 1，per_page 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 合法的分頁參數時操作成功

    Example: per_page 為 100 時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統對選單項目 "MENUITEM-001" 的修訂版本套用查詢條件，page 1，per_page 100
      Then 操作成功
