Feature: CreateOrOverwriteAutosave

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父導航必須存在

    Example: 父導航不存在時操作失敗
      When 系統為導航 "NAV-NONEXISTENT" 建立自動儲存，requesterId "Alice"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  Rule: 前置（參數）- title 為選填

    Example: 僅提供 title 時儲存修改後的標題
      Given 系統中有導航 "NAV-001"，title "Main Menu"，content "<!-- wp:navigation-link -->"
      When 系統為導航 "NAV-001" 建立自動儲存，requesterId "Alice"，title "Updated Menu"
      Then 操作成功
      And 導航修訂版本的 title 應為 "Updated Menu"

  Rule: 前置（參數）- content 為選填

    Example: 僅提供 content 時儲存修改後的內容
      Given 系統中有導航 "NAV-001"，title "Main Menu"，content "<!-- wp:navigation-link -->"
      When 系統為導航 "NAV-001" 建立自動儲存，requesterId "Alice"，content "<!-- wp:navigation-link {\"label\":\"Home\"} /-->"
      Then 操作成功
      And 導航修訂版本的 content 應為 "<!-- wp:navigation-link {\"label\":\"Home\"} /-->"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 建立一筆自動儲存類型的修訂版本記錄

    Example: 自動儲存的 parent 應指向原始導航 ID
      Given 系統中有導航 "NAV-001"，title "Main Menu"
      When 系統為導航 "NAV-001" 建立自動儲存，requesterId "Alice"，title "Draft Menu"
      Then 操作成功
      And 導航修訂版本的 parent 應為 "NAV-001"

  Rule: 後置（狀態）- 同一用戶的新自動儲存應覆蓋先前的自動儲存

    Example: 同一用戶第二次自動儲存覆蓋第一次
      Given 系統中有導航 "NAV-001"，title "Main Menu"
      And 用戶 "Alice" 對導航 "NAV-001" 已有自動儲存，title "First Draft"
      When 系統為導航 "NAV-001" 建立自動儲存，requesterId "Alice"，title "Second Draft"
      Then 操作成功
      And 用戶 "Alice" 對導航 "NAV-001" 的自動儲存數量應為 1
      And 導航修訂版本的 title 應為 "Second Draft"

  Rule: 後置（狀態）- 自動儲存不影響父導航的已發布內容

    Example: 建立自動儲存後父導航內容不變
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "publish"
      When 系統為導航 "NAV-001" 建立自動儲存，requesterId "Alice"，title "Draft Title"
      Then 操作成功
      And 導航 "NAV-001" 的 title 應為 "Main Menu"
      And 導航 "NAV-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- author 應設為建立自動儲存的用戶 ID

    Example: 自動儲存的 author 為建立者
      Given 系統中有導航 "NAV-001"，title "Main Menu"
      When 系統為導航 "NAV-001" 建立自動儲存，requesterId "Alice"，title "Alice Draft"
      Then 操作成功
      And 導航修訂版本的 author 應為 "Alice"
