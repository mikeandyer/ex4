Feature: CheckRenderPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證渲染區塊權限，requesterId 為匿名，requesterRole "CONTRIBUTOR"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Contributor 以上

    Example: Subscriber 無法渲染區塊
      When 系統驗證渲染區塊權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 若提供 postId 該文章必須存在

    Example: postId 指定的文章不存在時操作失敗
      When 系統驗證渲染區塊權限，requesterId "Alice"，requesterRole "AUTHOR"，postId "POST-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（參數）- 若提供 postId requesterId 必須具備編輯該文章的權限

    Example: Author 無法渲染他人文章的區塊
      Given 系統中有文章 "POST-001"，作者 "Bob"
      When 系統驗證渲染區塊權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，postId "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Contributor 以上驗證成功

    Example: Contributor 驗證渲染區塊權限成功
      When 系統驗證渲染區塊權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"
      Then 操作成功

    Example: Author 驗證渲染區塊權限成功
      When 系統驗證渲染區塊權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

  Rule: 後置（狀態）- 提供 postId 且具備編輯權限時驗證成功

    Example: Author 渲染自己文章的區塊
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證渲染區塊權限，requesterId "Alice"，requesterRole "AUTHOR"，postId "POST-001"
      Then 操作成功

    Example: Editor 渲染任何文章的區塊
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證渲染區塊權限，requesterId "Bob"，requesterRole "EDITOR"，postId "POST-001"
      Then 操作成功
