Feature: ApplyNavMenuItemPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 選單項目必須存在

    Example: 選單項目不存在時操作失敗
      When 系統對選單項目 "MENUITEM-NONEXISTENT" 執行部分更新，title "新標題"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 提供部分欄位時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"，status "publish"
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，title "新首頁"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新且未提供的欄位保持原值

    Example: 部分更新 title 時僅 title 變更
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"，status "publish"
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，title "新首頁"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 title 應為 "新首頁"
      And 選單項目 "MENUITEM-001" 的 url 應為 "https://example.com"
      And 選單項目 "MENUITEM-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- 提供 url 時 URL 應更新為新值

    Example: 更新 url
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，url "https://new.example.com"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 url 應為 "https://new.example.com"

  Rule: 後置（狀態）- 提供 status 時狀態應更新為新值

    Example: 更新 status
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，status "publish"
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，status "draft"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 status 應為 "draft"

  Rule: 後置（狀態）- 提供 parent 時父子關係應更新

    Example: 更新 parent
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，parent 0
      And 系統中有選單項目 "MENUITEM-002"，title "關於"
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，parent "MENUITEM-002"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 parent 應為 "MENUITEM-002"

  Rule: 後置（狀態）- 提供 menu_order 時排序應更新為新值

    Example: 更新 menu_order
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，menu_order 1
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，menu_order 5
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 menu_order 應為 5

  Rule: 後置（狀態）- 提供 target 時開啟方式應更新為新值

    Example: 更新 target
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，target "_blank"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 target 應為 "_blank"

  Rule: 後置（狀態）- 提供 classes 時 CSS classes 應更新為新值

    Example: 更新 classes
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，classes ["old-class"]
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，classes ["new-class", "active"]
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 classes 應包含 "new-class"
      And 選單項目 "MENUITEM-001" 的 classes 應包含 "active"

  Rule: 後置（狀態）- 可同時更新多個欄位

    Example: 同時更新 title 和 url
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，url "https://example.com"
      When 系統對選單項目 "MENUITEM-001" 執行部分更新，title "新首頁"，url "https://new.example.com"
      Then 操作成功
      And 選單項目 "MENUITEM-001" 的 title 應為 "新首頁"
      And 選單項目 "MENUITEM-001" 的 url 應為 "https://new.example.com"
