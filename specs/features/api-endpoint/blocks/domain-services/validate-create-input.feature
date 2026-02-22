Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- title 為必填

    Example: 未提供 title 時操作失敗
      When 系統驗證建立區塊輸入，title 為空，status "draft"
      Then 操作失敗
      And 錯誤訊息應為 "title is required"

  Rule: 前置（參數）- status 必須為有效值

    Example: 無效的 status 時操作失敗
      When 系統驗證建立區塊輸入，title "My Block"，status "invalid_status"
      Then 操作失敗
      And 錯誤訊息應為 "invalid block status"

  Rule: 前置（參數）- status 為 future 時 date 為必填且必須為未來日期

    Example: status 為 future 但未提供 date 時操作失敗
      When 系統驗證建立區塊輸入，title "My Block"，status "future"
      Then 操作失敗

    Example: status 為 future 但 date 為過去日期時操作失敗
      When 系統驗證建立區塊輸入，title "My Block"，status "future"，date "2020-01-01T00:00:00"
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有參數合法時驗證通過

    Example: 合法參數驗證成功
      When 系統驗證建立區塊輸入，title "My Block"，status "draft"
      Then 操作成功

    Example: status 為 future 且 date 為未來日期時驗證成功
      When 系統驗證建立區塊輸入，title "My Block"，status "future"，date "2099-12-31T23:59:59"
      Then 操作成功
