Feature: ApplyPartialPageUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統對頁面 "PAGE-NONEXISTENT" 執行部分更新，title "Updated"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（參數）- 至少提供一個可更新欄位

    Example: 僅提供 title 時更新成功
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "Old Title"，status "draft"
      When 系統對頁面 "PAGE-001" 執行部分更新，title "New Title"
      Then 操作成功
      And 頁面 "PAGE-001" 的 title 應為 "New Title"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 僅提供的欄位被更新，未提供的保持原值

    Example: 僅更新 title，content 保持不變
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "Old Title"，content "<p>Original</p>"，status "draft"
      When 系統對頁面 "PAGE-001" 執行部分更新，title "New Title"
      Then 操作成功
      And 頁面 "PAGE-001" 的 title 應為 "New Title"
      And 頁面 "PAGE-001" 的 content 應為 "<p>Original</p>"

  Rule: 後置（狀態）- 系統自動建立一筆修訂版

    Example: 更新後自動建立修訂版
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，status "draft"
      And 頁面 "PAGE-001" 的修訂版本數量為 0
      When 系統對頁面 "PAGE-001" 執行部分更新，title "Updated About"
      Then 操作成功
      And 頁面 "PAGE-001" 的修訂版本數量應為 1

  Rule: 後置（狀態）- modified 時間戳自動更新為當前時間

    Example: 更新後 modified 時間變更
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，status "draft"
      When 系統對頁面 "PAGE-001" 執行部分更新，title "Updated About"
      Then 操作成功
      And 頁面 "PAGE-001" 的 modified 應已更新

  Rule: 後置（狀態）- 可變更 parent

    Example: 從頂層移到子層
      Given 系統中有頁面 "PAGE-PARENT"，作者 "Alice"，title "Parent Page"
      And 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，parent 0
      When 系統對頁面 "PAGE-001" 執行部分更新，parent "PAGE-PARENT"
      Then 操作成功
      And 頁面 "PAGE-001" 的 parent 應為 "PAGE-PARENT"

    Example: 從子層提升到頂層
      Given 系統中有頁面 "PAGE-PARENT"，作者 "Alice"，title "Parent Page"
      And 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，parent "PAGE-PARENT"
      When 系統對頁面 "PAGE-001" 執行部分更新，parent 0
      Then 操作成功
      And 頁面 "PAGE-001" 的 parent 應為 0

  Rule: 後置（狀態）- 可變更 menu_order

    Example: 更新選單排序值
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，menu_order 0
      When 系統對頁面 "PAGE-001" 執行部分更新，menu_order 5
      Then 操作成功
      And 頁面 "PAGE-001" 的 menu_order 應為 5

  Rule: 後置（狀態）- 可新增或移除密碼保護

    Example: 新增密碼保護
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，password ""
      When 系統對頁面 "PAGE-001" 執行部分更新，password "secret123"
      Then 操作成功
      And 頁面 "PAGE-001" 的 content protected 應為 true

    Example: 移除密碼保護
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，password "secret123"
      When 系統對頁面 "PAGE-001" 執行部分更新，password ""
      Then 操作成功
      And 頁面 "PAGE-001" 的 content protected 應為 false
