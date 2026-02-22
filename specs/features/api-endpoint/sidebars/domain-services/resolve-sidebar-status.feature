Feature: ResolveSidebarStatus

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 側邊欄必須存在

    Example: 側邊欄不存在時操作失敗
      When 系統推導側邊欄 "sidebar-nonexistent" 的 status
      Then 操作失敗
      And 錯誤訊息應為 "sidebar not found"

  Rule: 前置（參數）- sidebar_id 為必填輸入

    Example: 提供已存在的 sidebar_id
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets ["widget-1"]
      When 系統推導側邊欄 "sidebar-1" 的 status
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- widgets 陣列不為空時 status 應為 active

    Example: 有 widget 時 status 為 active
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets ["widget-1","widget-2"]
      When 系統推導側邊欄 "sidebar-1" 的 status
      Then 操作成功
      And 側邊欄 "sidebar-1" 的 status 應為 "active"

  Rule: 後置（狀態）- widgets 陣列為空時 status 應為 inactive

    Example: 無 widget 時 status 為 inactive
      Given 系統中有側邊欄 "sidebar-2"，name "Footer"，widgets []
      When 系統推導側邊欄 "sidebar-2" 的 status
      Then 操作成功
      And 側邊欄 "sidebar-2" 的 status 應為 "inactive"

  Rule: 後置（狀態）- 回傳更新後的完整側邊欄資訊

    Example: 回傳完整側邊欄資訊
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，description "Main sidebar"，widgets ["widget-1"]
      When 系統推導側邊欄 "sidebar-1" 的 status
      Then 操作成功
      And 查詢結果的 id 應為 "sidebar-1"
      And 查詢結果的 name 應為 "Primary"
      And 查詢結果的 description 應為 "Main sidebar"
      And 查詢結果的 status 應為 "active"
