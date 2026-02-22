Feature: CheckUpdatePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | EDITOR     |
      | Bob   | AUTHOR     |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證更新導航權限，requesterId 為匿名，requesterRole "EDITOR"，navigationId "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 導航必須存在

    Example: 導航不存在時操作失敗
      When 系統驗證更新導航權限，requesterId "Alice"，requesterRole "EDITOR"，navigationId "NAV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法更新導航
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統驗證更新導航權限，requesterId "Bob"，requesterRole "AUTHOR"，navigationId "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- navigationId 為必填

    Example: 未提供 navigationId 時操作失敗
      When 系統驗證更新導航權限，requesterId "Alice"，requesterRole "EDITOR"，navigationId 未提供
      Then 操作失敗
      And 錯誤訊息應為 "navigation_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 具備更新導航權限時操作成功

    Example: Editor 驗證更新導航權限成功
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統驗證更新導航權限，requesterId "Alice"，requesterRole "EDITOR"，navigationId "NAV-001"
      Then 操作成功
