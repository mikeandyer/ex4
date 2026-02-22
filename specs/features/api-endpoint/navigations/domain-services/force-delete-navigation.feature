Feature: ForceDeleteNavigation

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | EDITOR     |
      | Bob   | AUTHOR     |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導航必須存在

    Example: 導航不存在時操作失敗
      When 系統永久刪除導航 "NAV-NONEXISTENT"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統永久刪除導航 "NAV-001"，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法永久刪除導航
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統永久刪除導航 "NAV-001"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- navigationId 為必填

    Example: 未提供 navigationId 時操作失敗
      When 系統永久刪除導航，navigationId 未提供，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "navigation_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 導航應從資料庫中永久移除

    Example: 永久刪除後導航不存在
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "publish"
      When 系統永久刪除導航 "NAV-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 以 "NAV-001" 查詢導航應為資源不存在

  Rule: 後置（狀態）- 刪除後以相同 navigation_id 查詢視為資源不存在

    Example: 永久刪除後查詢失敗
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "publish"
      When 系統永久刪除導航 "NAV-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 系統查詢導航 "NAV-001" 的存取權限應失敗，錯誤訊息為 "navigation not found"
