Feature: InsertNavMenuItemRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有以下導覽選單：
      | id       | name     |
      | MENU-001 | 主選單   |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 基本參數時操作成功
      When 系統建立選單項目記錄，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- id 應由系統自動產生

    Example: 建立選單項目後 id 自動產生
      When 系統建立選單項目記錄，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"
      Then 操作成功
      And 選單項目的 id 應已設定

  Rule: 後置（狀態）- status 未指定時應預設為 publish

    Example: 未指定 status 時預設為 publish
      When 系統建立選單項目記錄，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"
      Then 操作成功
      And 選單項目的 status 應為 "publish"

  Rule: 後置（狀態）- parent 未指定時應預設為 0

    Example: 未指定 parent 時預設為 0（頂層項目）
      When 系統建立選單項目記錄，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"
      Then 操作成功
      And 選單項目的 parent 應為 0

  Rule: 後置（狀態）- menu_order 未指定時應預設為 1

    Example: 未指定 menu_order 時預設為 1
      When 系統建立選單項目記錄，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"
      Then 操作成功
      And 選單項目的 menu_order 應為 1

  Rule: 後置（狀態）- classes 和 xfn 應以陣列形式儲存

    Example: classes 和 xfn 以陣列儲存
      When 系統建立選單項目記錄，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"，classes ["nav-link", "active"]，xfn ["friend"]
      Then 操作成功
      And 選單項目的 classes 應包含 "nav-link"
      And 選單項目的 classes 應包含 "active"
      And 選單項目的 xfn 應包含 "friend"

  Rule: 後置（狀態）- 選單項目應歸屬至指定的導覽選單

    Example: 選單項目歸屬至正確的導覽選單
      When 系統建立選單項目記錄，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"
      Then 操作成功
      And 選單項目的 menus 應為 "MENU-001"

  Rule: 後置（狀態）- 每個選單項目應僅歸屬於一個導覽選單

    Example: 選單項目僅歸屬一個選單
      When 系統建立選單項目記錄，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"
      Then 操作成功
      And 選單項目的 menus 應僅有 1 個
