Feature: ValidateSettingsInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- email 若提供必須為有效 email 格式

    Example: email 為無效格式時操作失敗
      When 系統驗證更新設定輸入，email "not-an-email"
      Then 操作失敗
      And 錯誤訊息應為 "invalid email address"

    Example: email 為空字串時操作失敗
      When 系統驗證更新設定輸入，email ""
      Then 操作失敗
      And 錯誤訊息應為 "invalid email address"

  Rule: 前置（參數）- timezone 若提供必須為有效時區字串

    Example: timezone 為無效值時操作失敗
      When 系統驗證更新設定輸入，timezone "Invalid/Zone"
      Then 操作失敗
      And 錯誤訊息應為 "invalid timezone"

  Rule: 前置（參數）- start_of_week 若提供必須為 0 到 6 的整數

    Example: start_of_week 為 7 時操作失敗
      When 系統驗證更新設定輸入，start_of_week 7
      Then 操作失敗
      And 錯誤訊息應為 "start_of_week must be between 0 and 6"

    Example: start_of_week 為負數時操作失敗
      When 系統驗證更新設定輸入，start_of_week -1
      Then 操作失敗
      And 錯誤訊息應為 "start_of_week must be between 0 and 6"

  Rule: 前置（參數）- show_on_front 若提供必須為 posts 或 page

    Example: show_on_front 為無效值時操作失敗
      When 系統驗證更新設定輸入，show_on_front "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "show_on_front must be posts or page"

  Rule: 前置（參數）- default_comment_status 若提供必須為 open 或 closed

    Example: default_comment_status 為無效值時操作失敗
      When 系統驗證更新設定輸入，default_comment_status "maybe"
      Then 操作失敗
      And 錯誤訊息應為 "default_comment_status must be open or closed"

  Rule: 前置（參數）- default_ping_status 若提供必須為 open 或 closed

    Example: default_ping_status 為無效值時操作失敗
      When 系統驗證更新設定輸入，default_ping_status "maybe"
      Then 操作失敗
      And 錯誤訊息應為 "default_ping_status must be open or closed"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有提供的欄位合法時驗證通過

    Example: 合法 email 與 timezone 驗證成功
      When 系統驗證更新設定輸入，email "admin@example.com"，timezone "Asia/Taipei"，start_of_week 1，show_on_front "posts"，default_comment_status "open"，default_ping_status "closed"
      Then 操作成功
