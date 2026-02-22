Feature: ApplyMenuItemQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有以下導覽選單：
      | id       | name     |
      | MENU-001 | 主選單   |
      | MENU-002 | 次選單   |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 無篩選條件時回傳所有選單項目
      Given 系統中有以下選單項目：
        | itemId       | title | menus    | status  |
        | MENUITEM-001 | 首頁  | MENU-001 | publish |
        | MENUITEM-002 | 關於  | MENU-001 | publish |
      When 系統對選單項目集合套用查詢條件
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 menus 時結果僅包含該導覽選單的選單項目

    Example: 篩選指定導覽選單的選單項目
      Given 系統中有以下選單項目：
        | itemId       | title | menus    | status  |
        | MENUITEM-001 | 首頁  | MENU-001 | publish |
        | MENUITEM-002 | 關於  | MENU-002 | publish |
      When 系統對選單項目集合套用查詢條件，menus "MENU-001"
      Then 操作成功
      And 查詢結果應包含選單項目 "MENUITEM-001"
      And 查詢結果不應包含選單項目 "MENUITEM-002"

  Rule: 後置（狀態）- 指定 status 時結果僅包含該狀態的選單項目

    Example: 篩選 draft 狀態的選單項目
      Given 系統中有以下選單項目：
        | itemId       | title | menus    | status  |
        | MENUITEM-001 | 首頁  | MENU-001 | publish |
        | MENUITEM-002 | 草稿  | MENU-001 | draft   |
      When 系統對選單項目集合套用查詢條件，status "draft"
      Then 操作成功
      And 查詢結果應包含選單項目 "MENUITEM-002"
      And 查詢結果不應包含選單項目 "MENUITEM-001"

  Rule: 後置（狀態）- 指定 search 時對標題進行關鍵字搜尋

    Example: 搜尋標題關鍵字
      Given 系統中有以下選單項目：
        | itemId       | title    | menus    | status  |
        | MENUITEM-001 | 首頁     | MENU-001 | publish |
        | MENUITEM-002 | 關於我們 | MENU-001 | publish |
      When 系統對選單項目集合套用查詢條件，search "關於"
      Then 操作成功
      And 查詢結果應包含選單項目 "MENUITEM-002"
      And 查詢結果不應包含選單項目 "MENUITEM-001"
