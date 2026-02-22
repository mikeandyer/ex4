Feature: FilterRevisionResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 值操作失敗
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"
      When 系統過濾導航修訂版本 "REV-001" 的回應欄位，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 回傳 rendered 欄位

    Example: view context 回傳完整 rendered 欄位
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"，title "Main Menu"，content "<!-- wp:navigation-link /-->"
      When 系統過濾導航修訂版本 "REV-001" 的回應欄位，context "view"
      Then 操作成功
      And 查詢結果應包含 id
      And 查詢結果應包含 author
      And 查詢結果應包含 date
      And 查詢結果應包含 date_gmt
      And 查詢結果應包含 modified
      And 查詢結果應包含 modified_gmt
      And 查詢結果應包含 parent
      And 查詢結果應包含 slug
      And 查詢結果應包含 guid
      And 查詢結果應包含 title rendered
      And 查詢結果應包含 content rendered

  Rule: 後置（狀態）- edit context 額外回傳 raw 欄位

    Example: edit context 回傳 title raw 與 content raw
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"，title "Main Menu"，content "<!-- wp:navigation-link /-->"
      When 系統過濾導航修訂版本 "REV-001" 的回應欄位，context "edit"
      Then 操作成功
      And 查詢結果應包含 title rendered
      And 查詢結果應包含 title raw
      And 查詢結果應包含 content rendered
      And 查詢結果應包含 content raw

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 不包含 date_gmt、modified、guid、content
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"，title "Main Menu"
      When 系統過濾導航修訂版本 "REV-001" 的回應欄位，context "embed"
      Then 操作成功
      And 查詢結果應包含 id
      And 查詢結果應包含 author
      And 查詢結果應包含 date
      And 查詢結果應包含 parent
      And 查詢結果應包含 slug
      And 查詢結果應包含 title rendered
      And 查詢結果不應包含 date_gmt
      And 查詢結果不應包含 modified
      And 查詢結果不應包含 modified_gmt
      And 查詢結果不應包含 guid
      And 查詢結果不應包含 content
