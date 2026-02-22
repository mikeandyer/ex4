Feature: FilterRevisionByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效 context 時操作失敗
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"，title "My Block"，content "<!-- wp:paragraph -->"
      When 系統依 context 過濾修訂版本欄位，revisionId "REV-001"，context "invalid"
      Then 操作失敗

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統依 context 過濾修訂版本欄位，revisionId <revisionId>，context <context>
      Then 操作失敗

      Examples:
        | 缺少參數   | revisionId | context |
        | revisionId |            | "view"  |
        | context    | "REV-001"  |         |

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳 rendered 欄位但不含 raw 欄位

    Example: view context 回傳正確欄位
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"，title "My Block"，content "<!-- wp:paragraph -->"
      When 系統依 context 過濾修訂版本欄位，revisionId "REV-001"，context "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "modified"
      And 查詢結果應包含欄位 "modified_gmt"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "guid"
      And 查詢結果的 title 應包含 "rendered"
      And 查詢結果的 title 不應包含 "raw"
      And 查詢結果的 content 應包含 "rendered"
      And 查詢結果的 content 不應包含 "raw"

  Rule: 後置（狀態）- edit context 回傳所有欄位包含 raw 與 rendered

    Example: edit context 回傳完整欄位
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"，title "My Block"，content "<!-- wp:paragraph -->"
      When 系統依 context 過濾修訂版本欄位，revisionId "REV-001"，context "edit"
      Then 操作成功
      And 查詢結果的 title 應包含 "raw"
      And 查詢結果的 title 應包含 "rendered"
      And 查詢結果的 content 應包含 "raw"
      And 查詢結果的 content 應包含 "rendered"
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "modified_gmt"
      And 查詢結果應包含欄位 "guid"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"，title "My Block"，content "<!-- wp:paragraph -->"
      When 系統依 context 過濾修訂版本欄位，revisionId "REV-001"，context "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果的 title 應包含 "rendered"
      And 查詢結果不應包含欄位 "content"
      And 查詢結果不應包含欄位 "date_gmt"
      And 查詢結果不應包含欄位 "modified_gmt"
      And 查詢結果不應包含欄位 "guid"

  Rule: 後置（狀態）- 任何 context 皆不回傳 excerpt 欄位

    Example: edit context 也不回傳 excerpt
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有修訂版本 "REV-001"，title "My Block"，content "<!-- wp:paragraph -->"
      When 系統依 context 過濾修訂版本欄位，revisionId "REV-001"，context "edit"
      Then 操作成功
      And 查詢結果不應包含欄位 "excerpt"
