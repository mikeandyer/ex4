Feature: CheckUpdatePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證更新頁面權限，requesterId 為匿名，requesterRole "AUTHOR"，pageId "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統驗證更新頁面權限，requesterId "Alice"，requesterRole "AUTHOR"，pageId "PAGE-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（狀態）- requester_id 必須為頁面作者且 Author 以上或 Editor 以上

    Example: Author 可更新自己的頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統驗證更新頁面權限，requesterId "Alice"，requesterRole "AUTHOR"，pageId "PAGE-001"
      Then 操作成功

    Example: Author 無法更新他人的頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Bob"，status "draft"
      When 系統驗證更新頁面權限，requesterId "Alice"，requesterRole "AUTHOR"，pageId "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 可更新任何人的頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統驗證更新頁面權限，requesterId "Bob"，requesterRole "EDITOR"，pageId "PAGE-001"
      Then 操作成功

  Rule: 前置（參數）- requested_status 為 publish 時 requesterRole 必須為 Author 以上

    Example: Contributor 無法將頁面設為 publish
      Given 系統中有頁面 "PAGE-001"，作者 "Dave"，status "draft"
      When 系統驗證更新頁面權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，pageId "PAGE-001"，requestedStatus "publish"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- requested_author_id 不等於 requester_id 時 requesterRole 必須為 Editor 以上

    Example: Author 無法指定他人為作者
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統驗證更新頁面權限，requesterId "Alice"，requesterRole "AUTHOR"，pageId "PAGE-001"，requestedAuthorId "Bob"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 具備所有權限時操作成功

    Example: Editor 驗證更新頁面權限成功
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統驗證更新頁面權限，requesterId "Bob"，requesterRole "EDITOR"，pageId "PAGE-001"
      Then 操作成功
