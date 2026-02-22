Feature: CheckListRevisionsPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
      | Bob   | EDITOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證列表選單項目修訂版本權限，requesterId 為匿名，requesterRole 為匿名，parentId "MENUITEM-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法查詢選單項目修訂版本列表
      When 系統驗證列表選單項目修訂版本權限，requesterId "Bob"，requesterRole "EDITOR"，parentId "MENUITEM-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 父選單項目必須存在

    Example: 父選單項目不存在時操作失敗
      When 系統驗證列表選單項目修訂版本權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，parentId "MENUITEM-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  Rule: 前置（參數）- parentId 為必填

    Example: 未提供 parentId 時操作失敗
      When 系統驗證列表選單項目修訂版本權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，parentId 未提供
      Then 操作失敗
      And 錯誤訊息應為 "menu item not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 且父選單項目存在時操作成功

    Example: Administrator 驗證列表修訂版本權限成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統驗證列表選單項目修訂版本權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，parentId "MENUITEM-001"
      Then 操作成功
