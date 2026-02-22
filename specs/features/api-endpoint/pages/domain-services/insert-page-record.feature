Feature: InsertPageRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- title 為必填欄位

    Example: 提供 title 時記錄建立成功
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- type 應固定為 page

    Example: 頁面的 type 為 page
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"
      Then 操作成功
      And 頁面的 type 應為 "page"

  Rule: 後置（狀態）- status 未指定時應預設為 draft

    Example: 未指定 status 時預設為 draft
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"
      Then 操作成功
      And 頁面的 status 應為 "draft"

  Rule: 後置（狀態）- comment_status 未指定時應預設為 open

    Example: 未指定 comment_status 時預設為 open
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"
      Then 操作成功
      And 頁面的 comment_status 應為 "open"

  Rule: 後置（狀態）- ping_status 未指定時應預設為 open

    Example: 未指定 ping_status 時預設為 open
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"
      Then 操作成功
      And 頁面的 ping_status 應為 "open"

  Rule: 後置（狀態）- author 未指定時應預設為當前用戶

    Example: 未指定 author 時預設為請求者
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"
      Then 操作成功
      And 頁面的 author 應為 "Alice"

  Rule: 後置（狀態）- parent 未指定時應預設為 0

    Example: 未指定 parent 時預設為頂層頁面
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"
      Then 操作成功
      And 頁面的 parent 應為 0

  Rule: 後置（狀態）- menu_order 未指定時應預設為 0

    Example: 未指定 menu_order 時預設為 0
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"
      Then 操作成功
      And 頁面的 menu_order 應為 0

  Rule: 後置（狀態）- 指定 password 時 content.protected 應為 true

    Example: 設定密碼保護
      When 系統建立頁面記錄，requesterId "Alice"，title "Secret Page"，password "mypassword"
      Then 操作成功
      And 頁面的 content protected 應為 true

  Rule: 後置（狀態）- 指定 date 與 status=future 時頁面應記錄排程日期

    Example: 排程發布設定
      When 系統建立頁面記錄，requesterId "Alice"，title "Scheduled Page"，status "future"，date "2025-12-31T00:00:00"
      Then 操作成功
      And 頁面的 status 應為 "future"
      And 頁面的 date 應為 "2025-12-31T00:00:00"

  Rule: 後置（狀態）- 指定 parent 時頁面應建立階層關係

    Example: 設定父頁面
      Given 系統中有頁面 "PAGE-PARENT"，作者 "Alice"，title "Parent Page"
      When 系統建立頁面記錄，requesterId "Alice"，title "Child Page"，parent "PAGE-PARENT"
      Then 操作成功
      And 頁面的 parent 應為 "PAGE-PARENT"

  Rule: 後置（狀態）- 指定 menu_order 時選單排序值應設為指定值

    Example: 設定選單排序
      When 系統建立頁面記錄，requesterId "Alice"，title "About Us"，menu_order 5
      Then 操作成功
      And 頁面的 menu_order 應為 5

  Rule: 後置（狀態）- 指定 template 時頁面應套用指定的佈景主題模板

    Example: 設定佈景主題模板
      When 系統建立頁面記錄，requesterId "Alice"，title "Full Width Page"，template "full-width"
      Then 操作成功
      And 頁面的 template 應為 "full-width"
