Feature: ValidateUpdateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 指定的外掛必須存在於系統中

    Example: 外掛不存在時操作失敗
      When 系統驗證更新外掛輸入，pluginId "nonexistent/plugin"，status "active"
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found"

  Rule: 前置（參數）- status 必須為 active 或 inactive

    Example: 無效的 status 值操作失敗
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，status "inactive"
      When 系統驗證更新外掛輸入，pluginId "akismet/akismet"，status "unknown"
      Then 操作失敗
      And 錯誤訊息應為 "invalid plugin status"

    Example: status 為空值時操作失敗
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，status "inactive"
      When 系統驗證更新外掛輸入，pluginId "akismet/akismet"，status 為空
      Then 操作失敗
      And 錯誤訊息應為 "invalid plugin status"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法輸入驗證通過

    Example: 有效 pluginId 與 status 時驗證成功
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，status "inactive"
      When 系統驗證更新外掛輸入，pluginId "akismet/akismet"，status "active"
      Then 操作成功
