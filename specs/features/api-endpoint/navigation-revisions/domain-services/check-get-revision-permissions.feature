Feature: CheckGetRevisionPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | EDITOR     |
      | Bob   | AUTHOR     |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證取得導航修訂版本權限，requesterId 為匿名，requesterRole "EDITOR"，parentId "NAV-001"，revisionId "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 父導航必須存在

    Example: 父導航不存在時操作失敗
      When 系統驗證取得導航修訂版本權限，requesterId "Alice"，requesterRole "EDITOR"，parentId "NAV-NONEXISTENT"，revisionId "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統驗證取得導航修訂版本權限，requesterId "Alice"，requesterRole "EDITOR"，parentId "NAV-001"，revisionId "REV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- 修訂版本的 parent 必須與指定的 parentId 匹配

    Example: 修訂版本不屬於指定導航時操作失敗
      Given 系統中有導航 "NAV-001"，status "publish"
      And 系統中有導航 "NAV-002"，status "publish"
      And 導航 "NAV-002" 有修訂版本 "REV-001"
      When 系統驗證取得導航修訂版本權限，requesterId "Alice"，requesterRole "EDITOR"，parentId "NAV-001"，revisionId "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- requesterRole 必須為 Editor 以上

    Example: Author 無法取得導航修訂版本
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"
      When 系統驗證取得導航修訂版本權限，requesterId "Bob"，requesterRole "AUTHOR"，parentId "NAV-001"，revisionId "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- parentId 為必填

    Example: 未提供 parentId 時操作失敗
      When 系統驗證取得導航修訂版本權限，requesterId "Alice"，requesterRole "EDITOR"，parentId 未提供，revisionId "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "parent_id is required"

  Rule: 前置（參數）- revisionId 為必填

    Example: 未提供 revisionId 時操作失敗
      When 系統驗證取得導航修訂版本權限，requesterId "Alice"，requesterRole "EDITOR"，parentId "NAV-001"，revisionId 未提供
      Then 操作失敗
      And 錯誤訊息應為 "revision_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 具備取得導航修訂版本權限時操作成功

    Example: Editor 驗證取得修訂版本權限成功
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"
      When 系統驗證取得導航修訂版本權限，requesterId "Alice"，requesterRole "EDITOR"，parentId "NAV-001"，revisionId "REV-001"
      Then 操作成功
