Feature: ResolvePageAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統查詢頁面 "PAGE-NONEXISTENT" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（參數）- page_id 為必填

    Example: 未提供 page_id 時操作失敗
      When 系統查詢頁面的存取權限，pageId 未提供，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page_id is required"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- status 為 PUBLISH 時任何人皆可存取

    Example: 已發布頁面任何人可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 DRAFT 時僅作者本人或 Editor 以上可存取

    Example: 草稿頁面作者可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: 草稿頁面 Editor 可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: 草稿頁面匿名用戶不可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 後置（狀態）- status 為 PENDING 時僅作者本人或 Editor 以上可存取

    Example: 待審頁面作者可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "pending"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 PRIVATE 時僅 Editor 以上可存取

    Example: 私密頁面 Editor 可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "private"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功
      And 查詢結果應允許存取

    Example: 私密頁面作者本人不可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "private"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 後置（狀態）- status 為 TRASH 時僅作者本人或 Editor 以上可存取

    Example: 回收桶頁面作者可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "trash"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- status 為 FUTURE 時僅作者本人或 Editor 以上可存取

    Example: 排程頁面作者可存取
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "future"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功
      And 查詢結果應允許存取

  Rule: 後置（狀態）- 未認證用戶僅可存取 PUBLISH 狀態的頁面

    Example: 未認證用戶存取 draft 應失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "draft"
      When 系統查詢頁面 "PAGE-001" 的存取權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "page not found"
