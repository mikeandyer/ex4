Feature: CheckListRevisionsPermissions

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
      When 系統驗證列表頁面修訂版本權限，requesterId 為匿名，requesterRole "AUTHOR"，parentId "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 父頁面必須存在

    Example: 父頁面不存在時操作失敗
      When 系統驗證列表頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（狀態）- requester_id 必須為父頁面作者且 Author 以上或 Editor 以上

    Example: Author 可列表自己頁面的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統驗證列表頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-001"
      Then 操作成功

    Example: Author 無法列表他人頁面的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Bob"，status "publish"
      When 系統驗證列表頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 可列表任何頁面的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統驗證列表頁面修訂版本權限，requesterId "Bob"，requesterRole "EDITOR"，parentId "PAGE-001"
      Then 操作成功

    Example: Contributor 無法列表頁面修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統驗證列表頁面修訂版本權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，parentId "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- parentId 為必填

    Example: 未提供 parentId 時操作失敗
      When 系統驗證列表頁面修訂版本權限，requesterId "Alice"，requesterRole "AUTHOR"，parentId 未提供
      Then 操作失敗
      And 錯誤訊息應為 "parent_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 具備權限時操作成功

    Example: Editor 驗證列表頁面修訂版本權限成功
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統驗證列表頁面修訂版本權限，requesterId "Bob"，requesterRole "EDITOR"，parentId "PAGE-001"
      Then 操作成功
