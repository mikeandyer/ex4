Feature: CheckCreatePermissions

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
      When 系統驗證建立頁面權限，requesterId 為匿名，requesterRole "AUTHOR"，status "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Contributor 以上

    Example: Subscriber 無法建立頁面
      When 系統驗證建立頁面權限，requesterId "Eve"，requesterRole "SUBSCRIBER"，status "draft"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- status 為 publish 時 requesterRole 必須為 Author 以上

    Example: Contributor 無法建立 publish 狀態頁面
      When 系統驗證建立頁面權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，status "publish"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- status 為 private 時 requesterRole 必須為 Author 以上

    Example: Contributor 無法建立 private 狀態頁面
      When 系統驗證建立頁面權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，status "private"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- status 為 future 時 requesterRole 必須為 Author 以上

    Example: Contributor 無法建立 future 狀態頁面
      When 系統驗證建立頁面權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，status "future"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- authorId 不等於 requesterId 時 requesterRole 必須為 Editor 以上

    Example: Author 無法指定他人為作者
      Given 用戶 "Bob" 的 ID 為 "USER-BOB"
      When 系統驗證建立頁面權限，requesterId "Alice"，requesterRole "AUTHOR"，status "draft"，authorId "USER-BOB"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Contributor 具備建立 draft 權限時操作成功

    Example: Contributor 驗證建立 draft 權限成功
      When 系統驗證建立頁面權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，status "draft"
      Then 操作成功

  Rule: 後置（狀態）- Editor 具備所有建立權限時操作成功

    Example: Editor 驗證建立 publish 權限成功
      When 系統驗證建立頁面權限，requesterId "Bob"，requesterRole "EDITOR"，status "publish"
      Then 操作成功
