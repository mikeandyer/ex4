Feature: ResolveRevisionAndFilterByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統查詢修訂版本 "REV-NONEXISTENT"，parentPostId "POST-001"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- 修訂版本的 parent 必須等於 parentPostId

    Example: 修訂版本不屬於指定父文章時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有文章 "POST-002"，作者 "Alice"
      And 文章 "POST-002" 有修訂版本 "REV-001"，title "Edit"
      When 系統查詢修訂版本 "REV-001"，parentPostId "POST-001"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- context 若提供必須為 view、edit、embed 之一

    Example: 無效的 context 值操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "Edit"
      When 系統查詢修訂版本 "REV-001"，parentPostId "POST-001"，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳 rendered 欄位

    Example: view context 回傳修訂版本基本資訊
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "My Post"，content "Hello World"，excerpt "Summary"
      When 系統查詢修訂版本 "REV-001"，parentPostId "POST-001"，context "view"
      Then 操作成功
      And 查詢結果的 id 應為 "REV-001"
      And 查詢結果的 parent 應為 "POST-001"
      And 查詢結果應包含 title rendered 欄位
      And 查詢結果應包含 content rendered 欄位
      And 查詢結果應包含 excerpt rendered 欄位

  Rule: 後置（狀態）- edit context 應回傳所有欄位含 raw

    Example: edit context 回傳含 raw 的完整資訊
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "My Post"
      When 系統查詢修訂版本 "REV-001"，parentPostId "POST-001"，context "edit"
      Then 操作成功
      And 查詢結果應包含 title raw 欄位
      And 查詢結果應包含 content raw 欄位
      And 查詢結果應包含 excerpt raw 欄位

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 僅回傳精簡欄位
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "My Post"
      When 系統查詢修訂版本 "REV-001"，parentPostId "POST-001"，context "embed"
      Then 操作成功
      And 查詢結果的 id 應為 "REV-001"
      And 查詢結果應包含 title rendered 欄位
      And 查詢結果應包含 excerpt rendered 欄位
      And 查詢結果不應包含 content 欄位
      And 查詢結果不應包含 guid 欄位
