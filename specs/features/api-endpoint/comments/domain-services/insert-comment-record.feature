Feature: InsertCommentRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- post 與 content 為必要寫入欄位

    Example: 未提供 post 時無法建立留言記錄
      When 系統建立留言記錄，requesterId "Bob"，content "Hello"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 已認證用戶的 author 自動設為 requesterId

    Example: 已認證用戶的 author 自動填入
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統建立留言記錄，requesterId "Bob"，post "POST-001"，content "Great post!"
      Then 操作成功
      And 留言 "COMMENT-001" 的 author 應為 "Bob"

  Rule: 後置（狀態）- 已認證用戶的 status 預設為 approve

    Example: 已認證用戶留言預設為 approve
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統建立留言記錄，requesterId "Bob"，post "POST-001"，content "Great post!"
      Then 操作成功
      And 留言 "COMMENT-001" 的 status 應為 "approve"

  Rule: 後置（狀態）- 匿名用戶的 status 預設為 hold

    Example: 匿名用戶留言預設為 hold
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統建立留言記錄，requesterId 為匿名，post "POST-001"，content "Anonymous comment"，author_name "Guest"，author_email "guest@example.com"
      Then 操作成功
      And 留言 "COMMENT-001" 的 status 應為 "hold"

  Rule: 後置（狀態）- Editor 以上可透過 status 參數覆蓋預設值

    Example: Editor 指定 status 為 hold
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統建立留言記錄，requesterId "Alice"，post "POST-001"，content "Moderated comment"，status "hold"
      Then 操作成功
      And 留言 "COMMENT-001" 的 status 應為 "hold"

  Rule: 後置（狀態）- type 預設為 comment

    Example: 留言類型預設為 comment
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統建立留言記錄，requesterId "Bob"，post "POST-001"，content "Great post!"
      Then 操作成功
      And 留言 "COMMENT-001" 的 type 應為 "comment"

  Rule: 後置（狀態）- date 自動設為當前時間

    Example: 留言日期自動設為當前時間
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統建立留言記錄，requesterId "Bob"，post "POST-001"，content "Great post!"
      Then 操作成功
      And 留言 "COMMENT-001" 的 date 應不為空

  Rule: 後置（狀態）- 指定 parent 時留言的 parent 應為指定值

    Example: 建立子留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-PARENT"，post "POST-001"，content "Parent comment"
      When 系統建立留言記錄，requesterId "Bob"，post "POST-001"，content "Reply!"，parent "COMMENT-PARENT"
      Then 操作成功
      And 留言 "COMMENT-001" 的 parent 應為 "COMMENT-PARENT"

  Rule: 後置（狀態）- 指定 author_url 時留言的 author_url 應為指定值

    Example: 設定作者網址
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統建立留言記錄，requesterId "Bob"，post "POST-001"，content "Great post!"，author_url "https://example.com"
      Then 操作成功
      And 留言 "COMMENT-001" 的 author_url 應為 "https://example.com"

  Rule: 後置（狀態）- 指定 meta 時留言應設定對應的自訂中繼資料

    Example: 設定自訂中繼資料
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統建立留言記錄，requesterId "Bob"，post "POST-001"，content "Great post!"，meta：
        | key        | value    |
        | custom_key | custom_value |
      Then 操作成功
      And 留言 "COMMENT-001" 的 meta "custom_key" 應為 "custom_value"
