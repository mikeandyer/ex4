Feature: ResolveNavMenu

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導覽選單必須存在

    Example: 導覽選單不存在時操作失敗
      When 系統查詢導覽選單 "MENU-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 導覽選單存在時操作成功
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，slug "main-menu"
      When 系統查詢導覽選單 "MENU-001"
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳所有欄位

    Example: 回傳完整導覽選單資訊
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，slug "main-menu"，description "網站主要導覽"
      When 系統查詢導覽選單 "MENU-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "meta"
      And 查詢結果應包含欄位 "locations"
      And 查詢結果應包含欄位 "auto_add"
