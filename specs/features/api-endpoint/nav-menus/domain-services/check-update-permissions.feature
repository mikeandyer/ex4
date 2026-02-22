Feature: CheckUpdatePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
      | Bob   | EDITOR        |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統驗證更新導覽選單權限，requesterId 為匿名，requesterRole 為匿名，menuId "MENU-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法更新導覽選單
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統驗證更新導覽選單權限，requesterId "Bob"，requesterRole "EDITOR"，menuId "MENU-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 導覽選單必須存在

    Example: 導覽選單不存在時操作失敗
      When 系統驗證更新導覽選單權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，menuId "MENU-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  Rule: 前置（參數）- menuId 為必填

    Example: 未提供 menuId 時操作失敗
      When 系統驗證更新導覽選單權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，menuId 未提供
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 且導覽選單存在時操作成功

    Example: Administrator 驗證更新導覽選單權限成功
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統驗證更新導覽選單權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"，menuId "MENU-001"
      Then 操作成功
