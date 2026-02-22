Feature: CreateOrOverwritePageAutosave

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父頁面必須存在

    Example: 父頁面不存在時操作失敗
      When 系統為頁面 "PAGE-NONEXISTENT" 建立自動儲存，requesterId "Alice"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（參數）- title 為選填

    Example: 僅提供 title 時儲存修改後的標題
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，content "<p>Hello</p>"
      When 系統為頁面 "PAGE-001" 建立自動儲存，requesterId "Alice"，title "About Our Team"
      Then 操作成功
      And 頁面修訂版本的 title 應為 "About Our Team"

  Rule: 前置（參數）- content 為選填

    Example: 僅提供 content 時儲存修改後的內容
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，content "<p>Hello</p>"
      When 系統為頁面 "PAGE-001" 建立自動儲存，requesterId "Alice"，content "<p>Updated content</p>"
      Then 操作成功
      And 頁面修訂版本的 content 應為 "<p>Updated content</p>"

  Rule: 前置（參數）- excerpt 為選填

    Example: 僅提供 excerpt 時儲存修改後的摘要
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統為頁面 "PAGE-001" 建立自動儲存，requesterId "Alice"，excerpt "Brief summary"
      Then 操作成功
      And 頁面修訂版本的 excerpt 應為 "Brief summary"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 建立一筆自動儲存類型的修訂版本記錄

    Example: 自動儲存的 parent 應指向原始頁面 ID
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統為頁面 "PAGE-001" 建立自動儲存，requesterId "Alice"，title "Draft About"
      Then 操作成功
      And 頁面修訂版本的 parent 應為 "PAGE-001"

  Rule: 後置（狀態）- 同一用戶的新自動儲存應覆蓋先前的自動儲存

    Example: 同一用戶第二次自動儲存覆蓋第一次
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      And 用戶 "Alice" 對頁面 "PAGE-001" 已有自動儲存，title "First Draft"
      When 系統為頁面 "PAGE-001" 建立自動儲存，requesterId "Alice"，title "Second Draft"
      Then 操作成功
      And 用戶 "Alice" 對頁面 "PAGE-001" 的自動儲存數量應為 1
      And 頁面修訂版本的 title 應為 "Second Draft"

  Rule: 後置（狀態）- 自動儲存不影響父頁面的已發布內容

    Example: 建立自動儲存後父頁面內容不變
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，status "publish"
      When 系統為頁面 "PAGE-001" 建立自動儲存，requesterId "Alice"，title "Draft Title"
      Then 操作成功
      And 頁面 "PAGE-001" 的 title 應為 "About Us"
      And 頁面 "PAGE-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- author 應設為建立自動儲存的用戶 ID

    Example: 自動儲存的 author 為建立者
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統為頁面 "PAGE-001" 建立自動儲存，requesterId "Bob"，title "Editor Draft"
      Then 操作成功
      And 頁面修訂版本的 author 應為 "Bob"
