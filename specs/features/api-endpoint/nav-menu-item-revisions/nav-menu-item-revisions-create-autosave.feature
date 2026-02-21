
Feature: 建立選單項目自動儲存
  作為 Administrator
  我想要為選單項目建立自動儲存
  以便在編輯過程中暫存變更而不影響已發布的選單項目

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-item-revisions/#create-a-nav-menu-item-revision-autosave

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立自動儲存
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 未認證用戶為選單項目 "ITEM-01" 建立自動儲存，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Administrator 可為選單項目建立自動儲存
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 為選單項目 "ITEM-01" 建立自動儲存，title 為 "新首頁"
      Then 操作成功

    Example: Editor 無法為選單項目建立自動儲存
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Charlie" 為選單項目 "ITEM-01" 建立自動儲存，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法為選單項目建立自動儲存
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Alice" 為選單項目 "ITEM-01" 建立自動儲存，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法為選單項目建立自動儲存
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Dave" 為選單項目 "ITEM-01" 建立自動儲存，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法為選單項目建立自動儲存
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Eve" 為選單項目 "ITEM-01" 建立自動儲存，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父選單項目存在性
  # ==========================================================

  Rule: 前置（存在性）- 父選單項目必須存在

    Example: 父選單項目不存在時無法建立自動儲存
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 為選單項目 "NONEXIST" 建立自動儲存，title 為 "新首頁"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  # ==========================================================
  # 建立自動儲存 — 各欄位
  # ==========================================================

  Rule: 後置（標題）- 可儲存修改後的標題

    Example: 建立自動儲存包含修改後的標題
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 為選單項目 "ITEM-01" 建立自動儲存，title 為 "新首頁"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "新首頁"
      And 查詢結果應包含欄位 "parent" 為 "ITEM-01"

  Rule: 後置（URL）- 可儲存修改後的 URL

    Example: 建立自動儲存包含修改後的 URL
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 為選單項目 "ITEM-01" 建立自動儲存，url 為 "https://example.com/new"
      Then 操作成功

  Rule: 後置（完整欄位）- 可同時儲存多個欄位

    Example: 建立自動儲存包含標題和 URL
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 為選單項目 "ITEM-01" 建立自動儲存：
        | title    | url                         |
        | 新首頁   | https://example.com/updated |
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "新首頁"

  # ==========================================================
  # 覆蓋行為
  # ==========================================================

  Rule: 後置（覆蓋）- 新的自動儲存覆蓋先前的自動儲存

    Example: 同一用戶的新自動儲存覆蓋舊自動儲存
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 用戶 "Admin" 已為選單項目 "ITEM-01" 建立自動儲存，title 為 "第一次儲存"
      When 用戶 "Admin" 為選單項目 "ITEM-01" 建立自動儲存，title 為 "第二次儲存"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "第二次儲存"

  # ==========================================================
  # 不影響父選單項目
  # ==========================================================

  Rule: 後置（隔離）- 自動儲存不影響父選單項目的已發布內容

    Example: 自動儲存後父選單項目標題不變
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 為選單項目 "ITEM-01" 建立自動儲存，title 為 "自動儲存標題"
      Then 操作成功
      And 選單項目 "ITEM-01" 的 title rendered 應仍為 "首頁"
