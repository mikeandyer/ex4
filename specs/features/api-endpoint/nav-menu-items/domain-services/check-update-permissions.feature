Feature: CheckUpdatePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
      | Bob   | EDITOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統驗證更新選單項目權限，requesterId 為匿名，requesterRole 為匿名，itemId "MENUITEM-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法更新選單項目
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統驗證更新選單項目權限，requesterId "Bob"，requesterRole "EDITOR"，itemId "MENUITEM-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 選單項目必須存在

    Example: 選單項目不存在時操作失敗
      When 系統驗證更新選單項目權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，itemId "MENUITEM-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  Rule: 前置（參數）- itemId 為必填

    Example: 未提供 itemId 時操作失敗
      When 系統驗證更新選單項目權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，itemId 未提供
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 且選單項目存在時操作成功

    Example: Administrator 驗證更新選單項目權限成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統驗證更新選單項目權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，itemId "MENUITEM-001"
      Then 操作成功
