Feature: FilterNavMenuByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 時操作失敗
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統以 "invalid" context 過濾導覽選單 "MENU-001" 的回應欄位
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳完整欄位

    Example: view context 回傳所有欄位
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，slug "main-menu"，description "網站主要導覽"
      When 系統以 "view" context 過濾導覽選單 "MENU-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "meta"
      And 查詢結果應包含欄位 "locations"
      And 查詢結果應包含欄位 "auto_add"

  Rule: 後置（狀態）- edit context 回傳完整欄位

    Example: edit context 回傳所有欄位
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，slug "main-menu"
      When 系統以 "edit" context 過濾導覽選單 "MENU-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "meta"
      And 查詢結果應包含欄位 "locations"
      And 查詢結果應包含欄位 "auto_add"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅包含精簡欄位
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，slug "main-menu"
      When 系統以 "embed" context 過濾導覽選單 "MENU-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "meta"
      And 查詢結果不應包含欄位 "locations"
      And 查詢結果不應包含欄位 "auto_add"
