Feature: PermanentlyDeleteNavMenu

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 佈景主題已註冊以下選單位置：
      | name    | description |
      | primary | 主要導覽    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導覽選單必須存在

    Example: 導覽選單不存在時操作失敗
      When 系統永久刪除導覽選單 "MENU-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 導覽選單存在時操作成功
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統永久刪除導覽選單 "MENU-001"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 導覽選單記錄應從資料庫中永久移除

    Example: 永久刪除導覽選單成功
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統永久刪除導覽選單 "MENU-001"
      Then 操作成功
      And 導覽選單 "MENU-001" 應不存在於資料庫

  Rule: 後置（狀態）- 刪除後以相同 menuId 查詢應視為資源不存在

    Example: 刪除後查詢應失敗
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統永久刪除導覽選單 "MENU-001"
      Then 操作成功
      And 以 menuId "MENU-001" 查詢應回傳 "nav menu not found"

  Rule: 後置（狀態）- 所屬的選單項目應失去選單歸屬關聯但不被刪除

    Example: 刪除後選單項目失去歸屬但仍存在
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      And 系統中有選單項目 "MENUITEM-001"，title "首頁"，menus "MENU-001"
      When 系統永久刪除導覽選單 "MENU-001"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 應存在於資料庫
      And 選單項目 "MENUITEM-001" 不應關聯到任何選單

  Rule: 後置（狀態）- 選單與佈景主題位置的指派關係應自動清除

    Example: 刪除後位置指派自動清除
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，locations ["primary"]
      When 系統永久刪除導覽選單 "MENU-001"
      Then 操作成功
      And 選單位置 "primary" 的 menu 應為 0

  Rule: 後置（狀態）- 回傳被刪除的導覽選單資訊

    Example: 回傳 deleted 與 previous 資訊
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統永久刪除導覽選單 "MENU-001"
      Then 操作成功
      And 回傳結果應包含 deleted 為 true
      And 回傳結果應包含 previous 物件
