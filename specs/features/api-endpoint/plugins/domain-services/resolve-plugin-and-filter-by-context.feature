Feature: ResolvePluginAndFilterByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 指定的外掛必須存在於系統中

    Example: 外掛不存在時操作失敗
      When 系統查詢外掛 "nonexistent/plugin" 並依 context "view" 過濾欄位
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found"

  Rule: 前置（參數）- context 若提供必須為 view、edit、embed 之一

    Example: 無效的 context 值操作失敗
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      When 系統查詢外掛 "akismet/akismet" 並依 context "invalid" 過濾欄位
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳基本欄位含 description rendered

    Example: view context 回傳外掛基本資訊
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"，version "5.0"
      When 系統查詢外掛 "akismet/akismet" 並依 context "view" 過濾欄位
      Then 操作成功
      And 查詢結果的 plugin 應為 "akismet/akismet"
      And 查詢結果的 name 應為 "Akismet"
      And 查詢結果的 status 應為 "active"
      And 查詢結果的 version 應為 "5.0"

  Rule: 後置（狀態）- edit context 應回傳所有欄位含 description raw

    Example: edit context 回傳含 raw 的完整資訊
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      When 系統查詢外掛 "akismet/akismet" 並依 context "edit" 過濾欄位
      Then 操作成功
      And 查詢結果應包含 description raw 欄位

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 僅回傳 plugin、status、name
      Given 系統中有外掛 "PLG-001"，plugin "akismet/akismet"，name "Akismet"，status "active"
      When 系統查詢外掛 "akismet/akismet" 並依 context "embed" 過濾欄位
      Then 操作成功
      And 查詢結果的 plugin 應為 "akismet/akismet"
      And 查詢結果的 status 應為 "active"
      And 查詢結果的 name 應為 "Akismet"
      And 查詢結果不應包含 version 欄位
