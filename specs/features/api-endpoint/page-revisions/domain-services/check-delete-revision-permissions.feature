Feature: CheckDeleteRevisionPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | AUTHOR     |
      | Bob   | EDITOR     |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證刪除頁面修訂版本權限，requesterId 為匿名，requesterRole "AUTHOR"，parentId "PAGE-001"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 父頁面必須存在

    Example: 父頁面不存在時操作失敗
      When 系統驗證刪除頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-NONEXISTENT"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統驗證刪除頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-001"，revisionId "REV-NONEXISTENT"，force true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- 修訂版本的 parent 必須與指定的 parentId 匹配

    Example: 修訂版本不屬於指定頁面時操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 系統中有頁面 "PAGE-002"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-002" 有修訂版本 "REV-001"
      When 系統驗證刪除頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-001"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- requester_id 必須為父頁面作者且 Author 以上或 Editor 以上

    Example: Author 可刪除自己頁面的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"
      When 系統驗證刪除頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-001"，revisionId "REV-001"，force true
      Then 操作成功

    Example: Author 無法刪除他人頁面的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Bob"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"
      When 系統驗證刪除頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-001"，revisionId "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 可刪除任何頁面的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"
      When 系統驗證刪除頁面修訂版本權限，requesterId "Bob"，requesterRole "EDITOR"，parentId "PAGE-001"，revisionId "REV-001"，force true
      Then 操作成功

  Rule: 前置（參數）- force 必須為 true

    Example: force 為 false 時操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"
      When 系統驗證刪除頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-001"，revisionId "REV-001"，force false
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 具備權限時操作成功

    Example: Editor 驗證刪除修訂版本權限成功
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"
      When 系統驗證刪除頁面修訂版本權限，requesterId "Bob"，requesterRole "EDITOR"，parentId "PAGE-001"，revisionId "REV-001"，force true
      Then 操作成功
