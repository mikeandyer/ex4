Feature: SaveAutosaveRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
      | Bob   | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父選單項目必須存在

    Example: 父選單項目不存在時操作失敗
      When 系統為選單項目 "MENUITEM-NONEXISTENT" 建立自動儲存，requesterId "Alice"，title "新標題"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  Rule: 前置（參數）- title 為選填

    Example: 僅提供 title 時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統為選單項目 "MENUITEM-001" 建立自動儲存，requesterId "Alice"，title "新首頁"
      Then 操作成功

  Rule: 前置（參數）- url 為選填

    Example: 僅提供 url 時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統為選單項目 "MENUITEM-001" 建立自動儲存，requesterId "Alice"，url "https://new.example.com"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 新的自動儲存修訂版本應建立並持久化

    Example: 自動儲存修訂版本建立成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統為選單項目 "MENUITEM-001" 建立自動儲存，requesterId "Alice"，title "新首頁"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 應有一筆自動儲存修訂版本

  Rule: 後置（狀態）- 修訂版本的 parent 欄位應指向原始選單項目 ID

    Example: 修訂版本的 parent 正確指向父選單項目
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統為選單項目 "MENUITEM-001" 建立自動儲存，requesterId "Alice"，title "新首頁"
      Then 操作成功
      And 自動儲存修訂版本的 parent 應為 "MENUITEM-001"

  Rule: 後置（狀態）- author 應設為當前請求者的用戶 ID

    Example: 修訂版本的 author 為請求者
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統為選單項目 "MENUITEM-001" 建立自動儲存，requesterId "Alice"，title "新首頁"
      Then 操作成功
      And 自動儲存修訂版本的 author 應為用戶 "Alice" 的 ID

  Rule: 後置（狀態）- 若同一用戶已有先前的自動儲存則新的應覆蓋舊的

    Example: 同一用戶的自動儲存覆蓋先前版本
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      And 用戶 "Alice" 已為選單項目 "MENUITEM-001" 建立自動儲存，title "暫存標題"
      When 系統為選單項目 "MENUITEM-001" 建立自動儲存，requesterId "Alice"，title "最新標題"
      Then 操作成功
      And 用戶 "Alice" 對選單項目 "MENUITEM-001" 的自動儲存應僅有 1 筆

  Rule: 後置（狀態）- date 應設為當前時間

    Example: 修訂版本的 date 為當前時間
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統為選單項目 "MENUITEM-001" 建立自動儲存，requesterId "Alice"，title "新首頁"
      Then 操作成功
      And 自動儲存修訂版本的 date 應已設定
