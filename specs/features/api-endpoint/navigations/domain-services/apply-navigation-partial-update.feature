Feature: ApplyNavigationPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導航必須存在

    Example: 導航不存在時操作失敗
      When 系統對導航 "NAV-NONEXISTENT" 執行部分更新，title "Updated"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  Rule: 前置（參數）- 至少提供一個可更新欄位

    Example: 僅提供 title 時更新成功
      Given 系統中有導航 "NAV-001"，title "Old Title"，status "draft"
      When 系統對導航 "NAV-001" 執行部分更新，title "New Title"
      Then 操作成功
      And 導航 "NAV-001" 的 title 應為 "New Title"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 僅提供的欄位被更新，未提供的保持原值

    Example: 僅更新 title，content 保持不變
      Given 系統中有導航 "NAV-001"，title "Old Title"，content "<!-- wp:navigation-link /-->"，status "draft"
      When 系統對導航 "NAV-001" 執行部分更新，title "New Title"
      Then 操作成功
      And 導航 "NAV-001" 的 title 應為 "New Title"
      And 導航 "NAV-001" 的 content 應為 "<!-- wp:navigation-link /-->"

  Rule: 後置（狀態）- 若提供 content 導航內容應更新為指定的區塊標記語言

    Example: 更新 content
      Given 系統中有導航 "NAV-001"，title "Main Menu"，content "<!-- wp:navigation-link /-->"，status "draft"
      When 系統對導航 "NAV-001" 執行部分更新，content "<!-- wp:navigation-link {\"label\":\"About\"} /-->"
      Then 操作成功
      And 導航 "NAV-001" 的 content 應為 "<!-- wp:navigation-link {\"label\":\"About\"} /-->"

  Rule: 後置（狀態）- 若提供 status 導航狀態應變更為指定值

    Example: 從 draft 變更為 publish
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "draft"
      When 系統對導航 "NAV-001" 執行部分更新，status "publish"
      Then 操作成功
      And 導航 "NAV-001" 的 status 應為 "publish"

    Example: 從 publish 變更為 private
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "publish"
      When 系統對導航 "NAV-001" 執行部分更新，status "private"
      Then 操作成功
      And 導航 "NAV-001" 的 status 應為 "private"

  Rule: 後置（狀態）- 若提供 slug 導航 slug 應更新為指定值

    Example: 更新 slug
      Given 系統中有導航 "NAV-001"，title "Main Menu"，slug "main-menu"，status "draft"
      When 系統對導航 "NAV-001" 執行部分更新，slug "new-nav-slug"
      Then 操作成功
      And 導航 "NAV-001" 的 slug 應為 "new-nav-slug"

  Rule: 後置（狀態）- modified 時間戳自動更新為當前時間

    Example: 更新後 modified 時間變更
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "draft"
      When 系統對導航 "NAV-001" 執行部分更新，title "Updated Menu"
      Then 操作成功
      And 導航 "NAV-001" 的 modified 應已更新

  Rule: 後置（狀態）- 系統自動建立一筆修訂版

    Example: 更新後自動建立修訂版
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "draft"
      And 導航 "NAV-001" 的修訂版本數量為 0
      When 系統對導航 "NAV-001" 執行部分更新，title "Updated Menu"
      Then 操作成功
      And 導航 "NAV-001" 的修訂版本數量應為 1
