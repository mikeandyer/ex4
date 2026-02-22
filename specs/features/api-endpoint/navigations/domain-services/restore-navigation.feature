Feature: RestoreNavigation

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | EDITOR     |
      | Bob   | AUTHOR     |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導航必須存在

    Example: 導航不存在時操作失敗
      When 系統還原導航 "NAV-NONEXISTENT"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  Rule: 前置（狀態）- 導航狀態必須為 trash

    Example: 非 trash 狀態的導航無法還原
      Given 系統中有導航 "NAV-001"，status "draft"
      When 系統還原導航 "NAV-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "navigation is not in trash"

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      Given 系統中有導航 "NAV-001"，status "trash"
      When 系統還原導航 "NAV-001"，requesterId 為匿名，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法還原導航
      Given 系統中有導航 "NAV-001"，status "trash"
      When 系統還原導航 "NAV-001"，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- navigationId 為必填

    Example: 未提供 navigationId 時操作失敗
      When 系統還原導航，navigationId 未提供，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "navigation_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 導航狀態應恢復為 draft

    Example: 還原後導航狀態為 draft
      Given 系統中有導航 "NAV-001"，status "trash"
      When 系統還原導航 "NAV-001"，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 導航 "NAV-001" 的 status 應為 "draft"
