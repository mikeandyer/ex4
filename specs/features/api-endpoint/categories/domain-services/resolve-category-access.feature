Feature: ResolveCategoryAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | EDITOR        |
      | Bob   | AUTHOR        |
      | Eve   | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 分類必須存在

    Example: 分類不存在時操作失敗
      When 系統查詢分類 "CAT-NONEXISTENT" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "category not found"

  Rule: 前置（參數）- context 為 edit 時 requester_id 必須為已認證用戶

    Example: edit context 匿名用戶存取失敗
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統查詢分類 "CAT-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- context 為 edit 時 requester_role 必須為 Editor 以上

    Example: edit context Author 存取失敗
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統查詢分類 "CAT-001" 的存取權限，requesterId "Bob"，requesterRole "AUTHOR"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 為公開存取任何人皆可存取

    Example: 匿名用戶可以 view context 存取分類
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統查詢分類 "CAT-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名，context "view"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- embed context 為公開存取任何人皆可存取

    Example: 匿名用戶可以 embed context 存取分類
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統查詢分類 "CAT-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名，context "embed"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- edit context 僅 Editor 以上可存取

    Example: Editor 以 edit context 存取分類成功
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統查詢分類 "CAT-001" 的存取權限，requesterId "Alice"，requesterRole "EDITOR"，context "edit"
      Then 操作成功
      And 查詢結果應允許存取
