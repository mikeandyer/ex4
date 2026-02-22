Feature: CheckListRevisionPermissions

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
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證查詢修訂版本列表權限，requesterId 為匿名，requesterRole "AUTHOR"，parentPostId "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 父文章必須存在

    Example: 父文章不存在時操作失敗
      When 系統驗證查詢修訂版本列表權限，requesterId "Alice"，requesterRole "AUTHOR"，parentPostId "POST-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（狀態）- requesterId 必須為父文章作者且 requesterRole 為 Author 以上或 requesterRole 為 Editor 以上

    Example: Contributor 非文章作者無法查詢修訂版本列表
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證查詢修訂版本列表權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，parentPostId "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢修訂版本列表
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證查詢修訂版本列表權限，requesterId "Eve"，requesterRole "SUBSCRIBER"，parentPostId "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件 ==========

  Rule: 前置（參數）- Author 為父文章作者時驗證通過

    Example: Author 查詢自己文章的修訂版本列表
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證查詢修訂版本列表權限，requesterId "Alice"，requesterRole "AUTHOR"，parentPostId "POST-001"
      Then 操作成功

  Rule: 後置（狀態）- Editor 以上可查詢任何文章的修訂版本列表

    Example: Editor 查詢他人文章的修訂版本列表
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證查詢修訂版本列表權限，requesterId "Bob"，requesterRole "EDITOR"，parentPostId "POST-001"
      Then 操作成功
