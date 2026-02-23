Feature: InsertWidgetRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有側邊欄 "sidebar-1"，name "Primary"

  # ========== 前置條件 ==========

  Rule: 前置（參數）- id_base 與 sidebar 為必要寫入欄位

    Example: 提供基本必填欄位建立小工具成功
      When 系統對小工具執行建立，id_base "text"，sidebar "sidebar-1"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- id 應由系統自動產生

    Example: 建立首個 text 類型小工具 id 為 text-1
      When 系統對小工具執行建立，id_base "text"，sidebar "sidebar-1"
      Then 操作成功
      And 小工具的 id 應符合格式 "text-{number}"

  Rule: 後置（狀態）- 同類型小工具已存在時數字編號應從最大值 +1 開始

    Example: 已有 text-2 時新建為 text-3
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統對小工具執行建立，id_base "text"，sidebar "sidebar-1"
      Then 操作成功
      And 小工具的 id 應為 "text-3"

  Rule: 後置（狀態）- 小工具應被加入指定的 sidebar

    Example: 小工具加入 sidebar-1
      When 系統對小工具執行建立，id_base "search"，sidebar "sidebar-1"
      Then 操作成功
      And 小工具的 sidebar 應為 "sidebar-1"

  Rule: 後置（狀態）- instance 若提供應設定為指定的小工具設定值

    Example: 提供 instance 設定
      When 系統對小工具執行建立，id_base "text"，sidebar "sidebar-1"，instance title "Welcome" content "Hello World"
      Then 操作成功
      And 小工具的 instance title 應為 "Welcome"
      And 小工具的 instance content 應為 "Hello World"

  Rule: 後置（狀態）- instance 未提供時應使用預設設定

    Example: 未提供 instance 使用預設設定
      When 系統對小工具執行建立，id_base "text"，sidebar "sidebar-1"
      Then 操作成功
      And 小工具的 instance 不為空
