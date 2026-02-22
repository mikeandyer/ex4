Feature: ApplyPluginStatusChange

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 外掛必須存在

    Example: 外掛不存在時操作失敗
      When 系統對外掛 "nonexistent/plugin" 更新狀態為 "active"
      Then 操作失敗

  Rule: 前置（參數）- status 指定目標狀態

    Example: 將外掛從 inactive 啟用為 active
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "inactive"
      When 系統對外掛 "akismet/akismet" 更新狀態為 "active"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "active"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 外掛的 status 應更新為指定值

    Example: inactive 變更為 active
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "inactive"
      When 系統對外掛 "akismet/akismet" 更新狀態為 "active"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "active"

    Example: active 變更為 inactive
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      When 系統對外掛 "akismet/akismet" 更新狀態為 "inactive"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "inactive"

  Rule: 後置（狀態）- 同狀態重複設定仍視為成功

    Example: 已 active 再設 active 操作成功
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      When 系統對外掛 "akismet/akismet" 更新狀態為 "active"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "active"

  Rule: 後置（狀態）- 唯讀欄位不受影響

    Example: 更新狀態後 name 不變
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "inactive"
      When 系統對外掛 "akismet/akismet" 更新狀態為 "active"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 name 應為 "Akismet"
