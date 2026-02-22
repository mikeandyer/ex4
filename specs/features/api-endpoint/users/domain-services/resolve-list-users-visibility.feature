Feature: ResolveListUsersVisibility

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | AUTHOR        |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- edit context 必須為已認證用戶

    Example: 匿名用戶使用 edit context 操作失敗
      When 系統決定用戶列表可見範圍，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- edit context 的 requesterRole 必須為 Administrator

    Example: Editor 使用 edit context 操作失敗
      When 系統決定用戶列表可見範圍，requesterId "Bob"，requesterRole "EDITOR"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- 提供 requested_roles 篩選時 requesterRole 必須為 Administrator

    Example: Editor 使用 roles 篩選操作失敗
      When 系統決定用戶列表可見範圍，requesterId "Bob"，requesterRole "EDITOR"，requestedRoles ["author"]
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 未認證用戶僅可見有已發布文章的用戶

    Example: 匿名用戶僅可見有已發布文章的用戶
      Given 系統中有用戶 "USR-001"，有已發布文章
      And 系統中有用戶 "USR-002"，無已發布文章
      When 系統決定用戶列表可見範圍，requesterId 為匿名，requesterRole 為匿名，context "view"
      Then 操作成功
      And 查詢結果應包含用戶 "USR-001"
      And 查詢結果不應包含用戶 "USR-002"

  Rule: 後置（狀態）- 非 Administrator 的已認證用戶僅可見有已發布文章的用戶

    Example: Editor 僅可見有已發布文章的用戶
      Given 系統中有用戶 "USR-001"，有已發布文章
      And 系統中有用戶 "USR-002"，無已發布文章
      When 系統決定用戶列表可見範圍，requesterId "Bob"，requesterRole "EDITOR"，context "view"
      Then 操作成功
      And 查詢結果應包含用戶 "USR-001"
      And 查詢結果不應包含用戶 "USR-002"

  Rule: 後置（狀態）- Administrator 可見所有用戶

    Example: Administrator 可見包含無已發布文章的用戶
      Given 系統中有用戶 "USR-001"，有已發布文章
      And 系統中有用戶 "USR-002"，無已發布文章
      When 系統決定用戶列表可見範圍，requesterId "Alice"，requesterRole "ADMINISTRATOR"，context "view"
      Then 操作成功
      And 查詢結果應包含用戶 "USR-001"
      And 查詢結果應包含用戶 "USR-002"
