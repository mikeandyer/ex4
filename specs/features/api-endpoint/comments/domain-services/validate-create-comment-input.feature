Feature: ValidateCreateCommentInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- post 為必填

    Example: 未提供 post 時操作失敗
      When 系統驗證建立留言輸入，content "Great post!"，is_anonymous false
      Then 操作失敗
      And 錯誤訊息應為 "post is required"

  Rule: 前置（參數）- post 對應的文章必須存在

    Example: 文章不存在時操作失敗
      When 系統驗證建立留言輸入，post "POST-NONEXISTENT"，content "Great post!"，is_anonymous false
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（參數）- 文章的 comment_status 必須為 open

    Example: 文章留言已關閉時操作失敗
      Given 系統中有文章 "POST-001"，comment_status "closed"，作者 "Bob"
      When 系統驗證建立留言輸入，post "POST-001"，content "Great post!"，is_anonymous false
      Then 操作失敗
      And 錯誤訊息應為 "comments are closed for this post"

  Rule: 前置（參數）- content 為必填

    Example: 未提供 content 時操作失敗
      Given 系統中有文章 "POST-001"，comment_status "open"，作者 "Bob"
      When 系統驗證建立留言輸入，post "POST-001"，is_anonymous false
      Then 操作失敗
      And 錯誤訊息應為 "content is required"

  Rule: 前置（參數）- 匿名留言時 author_name 為必填

    Example: 匿名留言未提供 author_name 時操作失敗
      Given 系統中有文章 "POST-001"，comment_status "open"，作者 "Bob"
      When 系統驗證建立留言輸入，post "POST-001"，content "Great post!"，is_anonymous true，author_email "anon@example.com"
      Then 操作失敗
      And 錯誤訊息應為 "author_name is required for anonymous comments"

  Rule: 前置（參數）- 匿名留言時 author_email 為必填

    Example: 匿名留言未提供 author_email 時操作失敗
      Given 系統中有文章 "POST-001"，comment_status "open"，作者 "Bob"
      When 系統驗證建立留言輸入，post "POST-001"，content "Great post!"，is_anonymous true，author_name "Anonymous"
      Then 操作失敗
      And 錯誤訊息應為 "author_email is required for anonymous comments"

  Rule: 前置（參數）- parent 若提供必須為已存在的留言

    Example: parent 留言不存在時操作失敗
      Given 系統中有文章 "POST-001"，comment_status "open"，作者 "Bob"
      When 系統驗證建立留言輸入，post "POST-001"，content "Reply!"，is_anonymous false，parent "COMMENT-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "parent comment not found"

  Rule: 前置（參數）- parent 若提供必須屬於同一篇文章

    Example: parent 留言屬於不同文章時操作失敗
      Given 系統中有文章 "POST-001"，comment_status "open"，作者 "Bob"
      And 系統中有文章 "POST-002"，comment_status "open"，作者 "Bob"
      And 系統中有留言 "COMMENT-001"，post "POST-002"，content "Original"
      When 系統驗證建立留言輸入，post "POST-001"，content "Reply!"，is_anonymous false，parent "COMMENT-001"
      Then 操作失敗
      And 錯誤訊息應為 "parent comment does not belong to this post"

  Rule: 前置（參數）- 密碼保護文章需提供正確密碼

    Example: 密碼保護文章未提供密碼時操作失敗
      Given 系統中有文章 "POST-001"，comment_status "open"，作者 "Bob"，password "secret123"
      When 系統驗證建立留言輸入，post "POST-001"，content "Great post!"，is_anonymous false
      Then 操作失敗
      And 錯誤訊息應為 "password required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有參數合法時驗證通過

    Example: 已認證用戶合法參數驗證成功
      Given 系統中有文章 "POST-001"，comment_status "open"，作者 "Bob"
      When 系統驗證建立留言輸入，post "POST-001"，content "Great post!"，is_anonymous false
      Then 操作成功

    Example: 匿名用戶合法參數驗證成功
      Given 系統中有文章 "POST-001"，comment_status "open"，作者 "Bob"
      When 系統驗證建立留言輸入，post "POST-001"，content "Great post!"，is_anonymous true，author_name "Anonymous"，author_email "anon@example.com"
      Then 操作成功
