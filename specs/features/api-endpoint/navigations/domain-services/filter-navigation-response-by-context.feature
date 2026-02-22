Feature: FilterNavigationResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 值操作失敗
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統過濾導航 "NAV-001" 的回應欄位，context "invalid"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  Rule: 前置（參數）- edit context 需要 requesterRole 為 Editor 以上

    Example: Author 使用 edit context 操作失敗
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統過濾導航 "NAV-001" 的回應欄位，context "edit"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: 匿名用戶使用 edit context 操作失敗
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統過濾導航 "NAV-001" 的回應欄位，context "edit"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- view context 回傳 rendered 欄位

    Example: view context 回傳完整 rendered 欄位
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "publish"
      When 系統過濾導航 "NAV-001" 的回應欄位，context "view"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應包含 id
      And 查詢結果應包含 date
      And 查詢結果應包含 date_gmt
      And 查詢結果應包含 modified
      And 查詢結果應包含 modified_gmt
      And 查詢結果應包含 slug
      And 查詢結果應包含 status
      And 查詢結果應包含 type
      And 查詢結果應包含 guid
      And 查詢結果應包含 title rendered
      And 查詢結果應包含 content rendered

  Rule: 後置（狀態）- edit context 額外回傳 raw 欄位

    Example: edit context 回傳 title raw 與 content raw
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "publish"
      When 系統過濾導航 "NAV-001" 的回應欄位，context "edit"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應包含 title rendered
      And 查詢結果應包含 title raw
      And 查詢結果應包含 content rendered
      And 查詢結果應包含 content raw

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 不包含 date_gmt、modified、status、content、guid
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "publish"
      When 系統過濾導航 "NAV-001" 的回應欄位，context "embed"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應包含 id
      And 查詢結果應包含 title rendered
      And 查詢結果應包含 slug
      And 查詢結果應包含 date
      And 查詢結果應包含 type
      And 查詢結果不應包含 date_gmt
      And 查詢結果不應包含 modified
      And 查詢結果不應包含 modified_gmt
      And 查詢結果不應包含 status
      And 查詢結果不應包含 content
      And 查詢結果不應包含 guid
