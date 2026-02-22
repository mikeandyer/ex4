Feature: FilterNavMenuItemByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 時操作失敗
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統以 "invalid" context 過濾選單項目 "MENUITEM-001" 的回應欄位
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳所有欄位且 title 僅含 rendered

    Example: view context 回傳 title.rendered
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統以 "view" context 過濾選單項目 "MENUITEM-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "title.rendered"
      And 查詢結果不應包含欄位 "title.raw"

  Rule: 後置（狀態）- edit context 回傳所有欄位且 title 額外含 raw

    Example: edit context 回傳 title.raw
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統以 "edit" context 過濾選單項目 "MENUITEM-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "title.rendered"
      And 查詢結果應包含欄位 "title.raw"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅包含精簡欄位
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"，url "https://example.com"
      When 系統以 "embed" context 過濾選單項目 "MENUITEM-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "type"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "meta"
      And 查詢結果不應包含欄位 "classes"
