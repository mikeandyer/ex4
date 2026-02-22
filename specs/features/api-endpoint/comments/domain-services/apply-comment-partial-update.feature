Feature: ApplyCommentPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 留言必須存在

    Example: 留言不存在時操作失敗
      When 系統對留言 "COMMENT-NONEXISTENT" 執行部分更新，content "Updated"
      Then 操作失敗

  Rule: 前置（參數）- author_email 若提供需為有效 email 格式

    Example: 無效 email 格式時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，author_email "invalid-email"
      Then 操作失敗

  Rule: 前置（參數）- author_url 若提供需為有效 URL 格式

    Example: 無效 URL 格式時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，author_url "not-a-url"
      Then 操作失敗

  Rule: 前置（參數）- status 若提供必須為 approve、hold、spam 或 trash 之一

    Example: 無效 status 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，status "invalid_status"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新未提供的欄位保持原值

    Example: 僅更新 content 時 status 保持不變
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，content "Original"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，content "Updated content"
      Then 操作成功
      And 留言 "COMMENT-001" 的 content.raw 應為 "Updated content"
      And 留言 "COMMENT-001" 的 status 應為 "approve"

  Rule: 後置（狀態）- 指定 content 時留言內容應更新為指定值

    Example: 更新留言內容
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，content "Old content"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，content "New content"
      Then 操作成功
      And 留言 "COMMENT-001" 的 content.raw 應為 "New content"

  Rule: 後置（狀態）- 指定 status 時留言狀態應更新為指定值

    Example: 從 approve 更新為 hold
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，status "hold"
      Then 操作成功
      And 留言 "COMMENT-001" 的 status 應為 "hold"

    Example: 標記為 spam
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，status "spam"
      Then 操作成功
      And 留言 "COMMENT-001" 的 status 應為 "spam"

  Rule: 後置（狀態）- 指定 author_name 時作者名稱應更新為指定值

    Example: 更新作者名稱
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author_name "Old Name"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，author_name "New Name"
      Then 操作成功
      And 留言 "COMMENT-001" 的 author_name 應為 "New Name"

  Rule: 後置（狀態）- 指定 author_email 時作者 email 應更新為指定值

    Example: 更新作者 email
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，author_email "new@example.com"
      Then 操作成功
      And 留言 "COMMENT-001" 的 author_email 應為 "new@example.com"

  Rule: 後置（狀態）- 指定 date 時留言日期應更新為指定值

    Example: 更新留言日期
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，date "2025-06-15T12:00:00"
      Then 操作成功
      And 留言 "COMMENT-001" 的 date 應為 "2025-06-15T12:00:00"

  Rule: 後置（狀態）- 指定 meta 時自訂中繼資料應更新為指定值

    Example: 更新留言中繼資料
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，meta：
        | key        | value     |
        | custom_key | new_value |
      Then 操作成功
      And 留言 "COMMENT-001" 的 meta "custom_key" 應為 "new_value"

  Rule: 後置（狀態）- 可同時更新多個欄位

    Example: 同時更新 content 和 status
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "hold"，content "Old content"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，content "New content"，status "approve"
      Then 操作成功
      And 留言 "COMMENT-001" 的 content.raw 應為 "New content"
      And 留言 "COMMENT-001" 的 status 應為 "approve"

  Rule: 後置（狀態）- post、author、type 不可透過更新修改

    Example: 嘗試更新 post 欄位不生效
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有文章 "POST-002"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統對留言 "COMMENT-001" 執行部分更新，content "Updated"
      Then 操作成功
      And 留言 "COMMENT-001" 的 post 應為 "POST-001"
