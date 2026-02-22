Feature: ResolvePostAccess

  Background:
    Given 系統中有以下用戶：
      | name   | role   |
      | Alice  | AUTHOR |
      | Bob    | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統查詢文章 "POST-NONEXISTENT" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- status 為 PUBLISH 時任何人皆可存取

    Example: 已發布文章任何人可存取
      Given 系統中有文章 "POST-001"，status "publish"，作者 "Alice"
      When 系統查詢文章 "POST-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 DRAFT 時僅作者本人或 Editor 以上可存取

    Example: 草稿文章作者可存取
      Given 系統中有文章 "POST-001"，status "draft"，作者 "Alice"
      When 系統查詢文章 "POST-001" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: 草稿文章 Editor 可存取
      Given 系統中有文章 "POST-001"，status "draft"，作者 "Alice"
      When 系統查詢文章 "POST-001" 的存取權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: 草稿文章匿名用戶不可存取
      Given 系統中有文章 "POST-001"，status "draft"，作者 "Alice"
      When 系統查詢文章 "POST-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 後置（狀態）- status 為 PRIVATE 時僅 Editor 以上可存取

    Example: 私密文章 Editor 可存取
      Given 系統中有文章 "POST-001"，status "private"，作者 "Alice"
      When 系統查詢文章 "POST-001" 的存取權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: 私密文章作者本人不可存取
      Given 系統中有文章 "POST-001"，status "private"，作者 "Alice"
      When 系統查詢文章 "POST-001" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 後置（狀態）- 未認證用戶僅可存取 PUBLISH 狀態的文章

    Example: 未認證用戶存取 draft 應失敗
      Given 系統中有文章 "POST-001"，status "draft"，作者 "Alice"
      When 系統查詢文章 "POST-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "post not found"
