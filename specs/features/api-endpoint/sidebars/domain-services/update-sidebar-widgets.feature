Feature: UpdateSidebarWidgets

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 側邊欄必須存在

    Example: 側邊欄不存在時操作失敗
      When 系統對側邊欄 "sidebar-nonexistent" 更新 widgets，widgets ["widget-1"]
      Then 操作失敗
      And 錯誤訊息應為 "sidebar not found"

  Rule: 前置（參數）- widgets 為選填字串陣列

    Example: 提供 widgets 陣列更新側邊欄
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets []
      When 系統對側邊欄 "sidebar-1" 更新 widgets，widgets ["widget-1","widget-2"]
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 指定的 widgets 應按新陣列的順序設定排列

    Example: widgets 按指定順序排列
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets ["widget-1"]
      When 系統對側邊欄 "sidebar-1" 更新 widgets，widgets ["widget-3","widget-1","widget-2"]
      Then 操作成功
      And 側邊欄 "sidebar-1" 的 widgets 應為 ["widget-3","widget-1","widget-2"]

  Rule: 後置（狀態）- 空陣列表示移除所有 widget

    Example: 空陣列清除所有 widgets
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets ["widget-1","widget-2"]
      When 系統對側邊欄 "sidebar-1" 更新 widgets，widgets []
      Then 操作成功
      And 側邊欄 "sidebar-1" 的 widgets 應為 []

  Rule: 後置（狀態）- 一個 widget 只能存在於一個 sidebar 中

    Example: 從其他 sidebar 移入 widget 時自動從原 sidebar 移除
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets ["widget-1"]
      And 系統中有側邊欄 "sidebar-2"，name "Footer"，widgets ["widget-2"]
      When 系統對側邊欄 "sidebar-1" 更新 widgets，widgets ["widget-1","widget-2"]
      Then 操作成功
      And 側邊欄 "sidebar-1" 的 widgets 應為 ["widget-1","widget-2"]
      And 側邊欄 "sidebar-2" 的 widgets 應為 []

  Rule: 後置（狀態）- 原本在此 sidebar 中但未出現在新 widgets 陣列中的 widget 應被移至停用區

    Example: 未包含的 widget 被移至停用區
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets ["widget-1","widget-2","widget-3"]
      When 系統對側邊欄 "sidebar-1" 更新 widgets，widgets ["widget-1"]
      Then 操作成功
      And 側邊欄 "sidebar-1" 的 widgets 應為 ["widget-1"]

  Rule: 後置（狀態）- 更新一個 sidebar 不影響其他未涉及的 sidebar

    Example: 其他 sidebar 不受影響
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"，widgets ["widget-1"]
      And 系統中有側邊欄 "sidebar-3"，name "Header"，widgets ["widget-5"]
      When 系統對側邊欄 "sidebar-1" 更新 widgets，widgets ["widget-1","widget-4"]
      Then 操作成功
      And 側邊欄 "sidebar-3" 的 widgets 應為 ["widget-5"]
