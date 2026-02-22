Feature: VerifyAutosaveIsolation

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父選單項目必須存在

    Example: 父選單項目不存在時操作失敗
      When 系統驗證自動儲存隔離性，parentId "MENUITEM-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 僅需 parentId 即可執行
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統驗證自動儲存隔離性，parentId "MENUITEM-001"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 父選單項目的所有欄位應保持不變

    Example: 自動儲存後父選單項目 title 不變
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"，status "publish"
      And 用戶 "Alice" 已為選單項目 "MENUITEM-001" 建立自動儲存，title "新首頁"
      When 系統驗證自動儲存隔離性，parentId "MENUITEM-001"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 title 應為 "首頁"
      And 選單項目 "MENUITEM-001" 的 url 應為 "https://example.com"
      And 選單項目 "MENUITEM-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- 自動儲存的變更應僅存在於修訂版本記錄中

    Example: 變更僅存在於修訂版本記錄
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      And 用戶 "Alice" 已為選單項目 "MENUITEM-001" 建立自動儲存，title "新首頁"，url "https://new.example.com"
      When 系統驗證自動儲存隔離性，parentId "MENUITEM-001"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 title 應為 "首頁"
      And 自動儲存修訂版本的 title 應為 "新首頁"
