Feature: ResolveNavMenuItem

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 選單項目必須存在

    Example: 選單項目不存在時操作失敗
      When 系統查詢選單項目 "MENUITEM-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 選單項目存在時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"，url "https://example.com"，menus "MENU-001"
      When 系統查詢選單項目 "MENUITEM-001"
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳所有欄位

    Example: 回傳完整選單項目資訊
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"，url "https://example.com"，menus "MENU-001"
      When 系統查詢選單項目 "MENUITEM-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "type"
      And 查詢結果應包含欄位 "type_label"
      And 查詢結果應包含欄位 "object"
      And 查詢結果應包含欄位 "object_id"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "menu_order"
      And 查詢結果應包含欄位 "target"
      And 查詢結果應包含欄位 "classes"
      And 查詢結果應包含欄位 "xfn"
      And 查詢結果應包含欄位 "attr_title"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "invalid"
      And 查詢結果應包含欄位 "meta"
      And 查詢結果應包含欄位 "menus"
