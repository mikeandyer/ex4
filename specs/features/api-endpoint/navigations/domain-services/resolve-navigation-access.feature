Feature: ResolveNavigationAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導航必須存在

    Example: 導航不存在時操作失敗
      When 系統查詢導航 "NAV-NONEXISTENT" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  Rule: 前置（參數）- navigation_id 為必填

    Example: 未提供 navigation_id 時操作失敗
      When 系統查詢導航的存取權限，navigationId 未提供，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "navigation_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- status 為 publish 時任何人皆可存取

    Example: 已發布導航任何人可存取
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統查詢導航 "NAV-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 draft 時僅 Editor 以上可存取

    Example: Editor 可存取 draft 導航
      Given 系統中有導航 "NAV-001"，status "draft"
      When 系統查詢導航 "NAV-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: Author 不可存取 draft 導航
      Given 系統中有導航 "NAV-001"，status "draft"
      When 系統查詢導航 "NAV-001" 的存取權限，requesterId "Bob"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（狀態）- status 為 private 時僅 Editor 以上可存取

    Example: Editor 可存取 private 導航
      Given 系統中有導航 "NAV-001"，status "private"
      When 系統查詢導航 "NAV-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 trash 時僅 Editor 以上可存取

    Example: Editor 可存取 trash 導航
      Given 系統中有導航 "NAV-001"，status "trash"
      When 系統查詢導航 "NAV-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 未認證用戶僅可存取 publish 狀態的導航

    Example: 未認證用戶存取 draft 應失敗
      Given 系統中有導航 "NAV-001"，status "draft"
      When 系統查詢導航 "NAV-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"
