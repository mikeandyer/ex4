Feature: ApplyRevisionQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- include 指定僅包含的修訂版本 ID

    Example: 指定 include 時結果僅包含指定 ID
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "First Edit"
      And 文章 "POST-001" 有修訂版本 "REV-002"，title "Second Edit"
      And 文章 "POST-001" 有修訂版本 "REV-003"，title "Third Edit"
      When 系統對文章 "POST-001" 的修訂版本套用查詢條件，include ["REV-001", "REV-003"]
      Then 操作成功
      And 查詢結果應有 2 筆

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 include 時結果應僅包含指定 ID 的修訂版本

    Example: include 篩選回傳指定修訂版本
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "First Edit"
      And 文章 "POST-001" 有修訂版本 "REV-002"，title "Second Edit"
      When 系統對文章 "POST-001" 的修訂版本套用查詢條件，include ["REV-001"]
      Then 操作成功
      And 查詢結果應有 1 筆
      And 查詢結果第 1 筆的 id 應為 "REV-001"

  Rule: 後置（狀態）- 指定 exclude 時結果應排除指定 ID 的修訂版本

    Example: exclude 篩選排除指定修訂版本
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "First Edit"
      And 文章 "POST-001" 有修訂版本 "REV-002"，title "Second Edit"
      And 文章 "POST-001" 有修訂版本 "REV-003"，title "Third Edit"
      When 系統對文章 "POST-001" 的修訂版本套用查詢條件，exclude ["REV-002"]
      Then 操作成功
      And 查詢結果應有 2 筆

  Rule: 後置（狀態）- 指定 search 時應對標題與內容進行關鍵字搜尋

    Example: search 篩選標題含關鍵字的修訂版本
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "Important Update"
      And 文章 "POST-001" 有修訂版本 "REV-002"，title "Minor Fix"
      When 系統對文章 "POST-001" 的修訂版本套用查詢條件，search "Important"
      Then 操作成功
      And 查詢結果應有 1 筆
      And 查詢結果第 1 筆的 id 應為 "REV-001"
