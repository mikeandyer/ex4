Feature: PermanentlyDeleteNavMenuItem

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 選單項目必須存在

    Example: 選單項目不存在時操作失敗
      When 系統永久刪除選單項目 "MENUITEM-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 選單項目存在時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統永久刪除選單項目 "MENUITEM-001"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 選單項目記錄應從資料庫中永久移除

    Example: 永久刪除選單項目成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統永久刪除選單項目 "MENUITEM-001"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 應不存在於資料庫

  Rule: 後置（狀態）- 刪除後以相同 itemId 查詢應視為資源不存在

    Example: 刪除後查詢應失敗
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統永久刪除選單項目 "MENUITEM-001"
      Then 操作成功
      And 以 itemId "MENUITEM-001" 查詢應回傳 "menu item not found"

  Rule: 後置（狀態）- 子項目的 parent 欄位應自動重設為 0

    Example: 刪除後子項目提升為頂層
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      And 系統中有選單項目 "MENUITEM-002"，title "子頁面"，type "custom"，parent "MENUITEM-001"
      When 系統永久刪除選單項目 "MENUITEM-001"
      Then 操作成功
      And 選單項目 "MENUITEM-002" 的 parent 應為 0

  Rule: 後置（狀態）- 回傳被刪除的選單項目資訊

    Example: 回傳 deleted 與 previous 資訊
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統永久刪除選單項目 "MENUITEM-001"
      Then 操作成功
      And 回傳結果應包含 deleted 為 true
      And 回傳結果應包含 previous 物件
