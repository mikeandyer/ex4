Feature: PermanentlyDeleteRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 修訂版本必須存在且歸屬正確

    Example: 修訂版本不存在時操作失敗
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統永久刪除選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 正確的參數時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有修訂版本 "REV-001"
      When 系統永久刪除選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-001"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 修訂版本記錄應從資料庫中永久移除

    Example: 永久刪除修訂版本成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有修訂版本 "REV-001"
      When 系統永久刪除選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-001"
      Then 操作成功
      And 修訂版本 "REV-001" 應不存在於資料庫

  Rule: 後置（狀態）- 刪除後以相同 revisionId 查詢應視為資源不存在

    Example: 刪除後查詢應失敗
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有修訂版本 "REV-001"
      When 系統永久刪除選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-001"
      Then 操作成功
      And 以 revisionId "REV-001" 查詢應回傳 "revision not found"

  Rule: 後置（狀態）- 父選單項目的所有欄位應保持不變

    Example: 刪除修訂版本不影響父選單項目
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"，status "publish"
      And 選單項目 "MENUITEM-001" 有修訂版本 "REV-001"
      When 系統永久刪除選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-001"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 title 應為 "首頁"
      And 選單項目 "MENUITEM-001" 的 url 應為 "https://example.com"
      And 選單項目 "MENUITEM-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- 父選單項目的修訂版本數量應減少 1

    Example: 修訂版本數量減少
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有 3 筆修訂版本，包含 "REV-001"
      When 系統永久刪除選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-001"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的修訂版本數量應為 2
