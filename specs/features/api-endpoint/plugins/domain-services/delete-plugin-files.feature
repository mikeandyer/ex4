Feature: DeletePluginFiles

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 指定的外掛必須存在於系統中

    Example: 外掛不存在時操作失敗
      When 系統刪除外掛 "nonexistent/plugin"
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found"

  Rule: 前置（狀態）- 外掛的 status 必須為 inactive

    Example: active 狀態的外掛不可刪除
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      When 系統刪除外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "plugin must be deactivated before deleting"

  Rule: 前置（參數）- pluginId 指定要刪除的外掛

    Example: 指定 inactive 外掛執行刪除
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "inactive"
      When 系統刪除外掛 "akismet/akismet"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 外掛應從系統中永久移除

    Example: 刪除後以相同 pluginId 查詢視為資源不存在
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "inactive"
      When 系統刪除外掛 "akismet/akismet"
      Then 操作成功
      And 以 "akismet/akismet" 查詢外掛應為資源不存在

  Rule: 後置（狀態）- 刪除不影響系統中的其他外掛

    Example: 刪除一個外掛不影響另一個外掛
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "inactive"
      And 系統中有外掛 "PLG-002"，plugin "hello-dolly/hello"，name "Hello Dolly"，status "active"
      When 系統刪除外掛 "akismet/akismet"
      Then 操作成功
      And 外掛 "hello-dolly/hello" 的 status 應為 "active"

  Rule: 後置（狀態）- 回傳被刪除外掛的資訊含 deleted 標記

    Example: 刪除回傳含 deleted true 標記
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "inactive"
      When 系統刪除外掛 "akismet/akismet"
      Then 操作成功
      And 查詢結果的 deleted 應為 true
