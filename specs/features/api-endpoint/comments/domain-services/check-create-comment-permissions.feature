Feature: CheckCreateCommentPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 未認證且系統不允許匿名留言時操作失敗

    Example: 匿名用戶在不允許匿名留言的系統中操作失敗
      When 系統驗證建立留言權限，requesterId 為匿名，requesterRole 為匿名，allow_anonymous false
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 指定 status 欄位時 requesterRole 必須為 Editor 以上

    Example: Author 指定 status 時操作失敗
      When 系統驗證建立留言權限，requesterId "Bob"，requesterRole "AUTHOR"，allow_anonymous true，status "approve"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 指定 status 時操作失敗
      When 系統驗證建立留言權限，requesterId "Eve"，requesterRole "SUBSCRIBER"，allow_anonymous true，status "hold"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- allow_anonymous 為必要參數

    Example: 未提供 allow_anonymous 時操作失敗
      When 系統驗證建立留言權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 已認證用戶可建立留言

    Example: 已認證用戶建立留言權限驗證成功
      When 系統驗證建立留言權限，requesterId "Bob"，requesterRole "AUTHOR"，allow_anonymous false
      Then 操作成功

  Rule: 後置（狀態）- 匿名用戶在允許匿名留言時可建立留言

    Example: 匿名用戶在允許匿名留言的系統中驗證成功
      When 系統驗證建立留言權限，requesterId 為匿名，requesterRole 為匿名，allow_anonymous true
      Then 操作成功

  Rule: 後置（狀態）- Editor 以上可指定 status

    Example: Editor 指定 status 驗證成功
      When 系統驗證建立留言權限，requesterId "Alice"，requesterRole "EDITOR"，allow_anonymous true，status "approve"
      Then 操作成功
