Feature: ValidateUpdateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 選單項目必須存在

    Example: 選單項目不存在時操作失敗
      When 系統驗證更新選單項目 "MENUITEM-NONEXISTENT" 的輸入，title "新標題"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  Rule: 前置（參數）- 所有欄位皆為選填

    Example: 僅提供 title 時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統驗證更新選單項目 "MENUITEM-001" 的輸入，title "新首頁"
      Then 操作成功

  Rule: 前置（參數）- status 若提供僅允許 draft 或 publish

    Example: 無效的 status 值時操作失敗
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統驗證更新選單項目 "MENUITEM-001" 的輸入，status "trash"
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 有效輸入驗證通過時操作成功

    Example: 有效輸入驗證成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"，type "custom"
      When 系統驗證更新選單項目 "MENUITEM-001" 的輸入，status "draft"
      Then 操作成功
