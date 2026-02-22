Feature: ResolveUserAccess

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | AUTHOR        |
      | Bob     | ADMINISTRATOR |
      | Charlie | EDITOR        |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統查詢用戶 "USR-NONEXISTENT" 的存取權限，requesterId "Bob"，requesterRole "ADMINISTRATOR"，isMeEndpoint false
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  Rule: 前置（狀態）- /me 端點必須為已認證用戶

    Example: /me 端點匿名請求時操作失敗
      When 系統查詢用戶 "USR-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名，isMeEndpoint true
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 有已發布文章的用戶任何人皆可存取

    Example: 未認證用戶存取有已發布文章的用戶成功
      Given 系統中有用戶 "USR-001"，username "author1"，role "AUTHOR"
      And 用戶 "USR-001" 有已發布文章
      When 系統查詢用戶 "USR-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名，isMeEndpoint false
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 查詢自己的資料任何已認證用戶皆可存取

    Example: 已認證用戶存取自身資料成功
      Given 系統中有用戶 "USR-ALICE"，username "alice"，role "AUTHOR"
      When 系統查詢用戶 "USR-ALICE" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"，isMeEndpoint false
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- /me 端點等同查詢當前已認證用戶自身的資料

    Example: /me 端點已認證用戶存取成功
      Given 系統中有用戶 "USR-ALICE"，username "alice"，role "AUTHOR"
      When 系統查詢用戶 "USR-ALICE" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"，isMeEndpoint true
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 無已發布文章的用戶僅 Administrator 可存取

    Example: Administrator 存取無已發布文章的用戶成功
      Given 系統中有用戶 "USR-002"，username "newuser"，role "SUBSCRIBER"
      And 用戶 "USR-002" 無已發布文章
      When 系統查詢用戶 "USR-002" 的存取權限，requesterId "Bob"，requesterRole "ADMINISTRATOR"，isMeEndpoint false
      Then 操作成功
      And 查詢結果應允許存取

    Example: Editor 存取無已發布文章的用戶失敗
      Given 系統中有用戶 "USR-002"，username "newuser"，role "SUBSCRIBER"
      And 用戶 "USR-002" 無已發布文章
      When 系統查詢用戶 "USR-002" 的存取權限，requesterId "Charlie"，requesterRole "EDITOR"，isMeEndpoint false
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

    Example: 匿名用戶存取無已發布文章的用戶失敗
      Given 系統中有用戶 "USR-002"，username "newuser"，role "SUBSCRIBER"
      And 用戶 "USR-002" 無已發布文章
      When 系統查詢用戶 "USR-002" 的存取權限，requesterId 為匿名，requesterRole 為匿名，isMeEndpoint false
      Then 操作失敗
      And 錯誤訊息應為 "user not found"
