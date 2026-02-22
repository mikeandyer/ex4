Feature: RetrieveSidebar

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 若提供必須為 view、edit 或 embed

    Example: context 為無效值時操作失敗
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"
      When 系統取得側邊欄 "sidebar-1"，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view 或 edit context 應回傳完整欄位

    Example: view context 回傳完整側邊欄資訊
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，description "Main sidebar"，widgets ["widget-1","widget-2"]
      When 系統取得側邊欄 "sidebar-1"，context "view"
      Then 操作成功
      And 查詢結果的 id 應為 "sidebar-1"
      And 查詢結果的 name 應為 "Primary"
      And 查詢結果的 description 應為 "Main sidebar"
      And 查詢結果的 status 應為 "active"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳 id 與 name
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，description "Main sidebar"
      When 系統取得側邊欄 "sidebar-1"，context "embed"
      Then 操作成功
      And 查詢結果的 id 應為 "sidebar-1"
      And 查詢結果的 name 應為 "Primary"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "status"

  Rule: 後置（狀態）- status 由 widgets 列表自動推導

    Example: 有 widget 時 status 為 active
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets ["widget-1"]
      When 系統取得側邊欄 "sidebar-1"，context "view"
      Then 操作成功
      And 查詢結果的 status 應為 "active"

    Example: 無 widget 時 status 為 inactive
      Given 系統中有側邊欄 "sidebar-2"，name "Footer"，widgets []
      When 系統取得側邊欄 "sidebar-2"，context "view"
      Then 操作成功
      And 查詢結果的 status 應為 "inactive"
