Feature: 建立留言
  作為用戶或訪客
  我想要在文章下方建立留言
  以便參與討論

  # 參考: https://developer.wordpress.org/rest-api/reference/comments/#create-a-comment

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 已認證用戶可建立留言

    Example: 已認證用戶可在文章上建立留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Bob" 建立留言，文章為 "POST-001"，內容為 "Great post!"
      Then 操作成功
      And 留言的 author 應為用戶 "Bob" 的 ID
      And 留言的 author_name 應為 "Bob"
      And 留言的 status 應為 "approve"
      And 留言的 type 應為 "comment"

  Rule: 前置（匿名）- 匿名用戶可建立留言（依網站設定）

    Example: 匿名用戶建立留言（提供作者資訊）
      Given 系統允許匿名留言
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 未認證用戶建立留言：
        | post     | content          | author_name | author_email        |
        | POST-001 | Anonymous says!  | Visitor     | visitor@example.com |
      Then 操作成功
      And 留言的 author_name 應為 "Visitor"
      And 留言的 status 應為 "hold"

    Example: 匿名用戶未提供 author_name 無法建立留言
      Given 系統允許匿名留言
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 未認證用戶建立留言：
        | post     | content    | author_email        |
        | POST-001 | No name!   | visitor@example.com |
      Then 操作失敗
      And 錯誤訊息應為 "author_name is required for anonymous comments"

    Example: 匿名用戶未提供 author_email 無法建立留言
      Given 系統允許匿名留言
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 未認證用戶建立留言：
        | post     | content     | author_name |
        | POST-001 | No email!   | Visitor     |
      Then 操作失敗
      And 錯誤訊息應為 "author_email is required for anonymous comments"

    Example: 系統不允許匿名留言時匿名用戶無法建立留言
      Given 系統不允許匿名留言
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 未認證用戶建立留言：
        | post     | content     | author_name | author_email        |
        | POST-001 | Cannot post | Visitor     | visitor@example.com |
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- post 和 content 為必填

    Example: 未提供 post 無法建立留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 建立留言但未提供 post
      Then 操作失敗
      And 錯誤訊息應為 "post is required"

    Example: 未提供 content 無法建立留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Bob" 建立留言，文章為 "POST-001" 但未提供內容
      Then 操作失敗
      And 錯誤訊息應為 "content is required"

    Example: post 不存在無法建立留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 建立留言，文章為 "NONEXIST"，內容為 "Hello"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # 文章留言狀態 (comment_status)
  # ==========================================================

  Rule: 前置（文章狀態）- 文章 comment_status 必須為 open

    Example: 文章 comment_status 為 closed 時無法建立留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title       | status  | comment_status |
        | POST-001 | Alice  | Closed Post | PUBLISH | closed         |
      When 用戶 "Bob" 建立留言，文章為 "POST-001"，內容為 "Cannot comment"
      Then 操作失敗
      And 錯誤訊息應為 "comments are closed for this post"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 已認證用戶留言預設為 approve，匿名為 hold

    Example: 已認證用戶留言預設狀態為 approve
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Bob" 建立留言，文章為 "POST-001"，內容為 "Good post"
      Then 操作成功
      And 留言的 status 應為 "approve"

    Example: 匿名用戶留言預設狀態為 hold
      Given 系統允許匿名留言
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 未認證用戶建立留言：
        | post     | content       | author_name | author_email        |
        | POST-001 | Anonymous msg | Visitor     | visitor@example.com |
      Then 操作成功
      And 留言的 status 應為 "hold"

  # ==========================================================
  # Editor+ 可指定狀態
  # ==========================================================

  Rule: 後置（狀態）- Editor+ 可在建立時指定留言狀態

    Example: Editor 可建立留言並指定狀態為 approve
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Charlie" 建立留言：
        | post     | content        | status  |
        | POST-001 | Editor comment | approve |
      Then 操作成功
      And 留言的 status 應為 "approve"

    Example: Editor 可建立留言並指定狀態為 hold
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Charlie" 建立留言：
        | post     | content        | status |
        | POST-001 | Held comment   | hold   |
      Then 操作成功
      And 留言的 status 應為 "hold"

  Rule: 前置（角色限制）- 非 Editor 的用戶無法指定留言狀態

    Example: Subscriber 無法指定留言狀態
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Bob" 建立留言：
        | post     | content     | status |
        | POST-001 | My comment  | hold   |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 串聯留言 (parent)
  # ==========================================================

  Rule: 後置（串聯）- 可建立回覆留言（串聯留言）

    Example: 建立回覆留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      And 系統中有以下留言：
        | id      | post     | author_name | content        | status  |
        | CMT-001 | POST-001 | Alice       | Original post  | approve |
      When 用戶 "Bob" 建立留言：
        | post     | content         | parent  |
        | POST-001 | I agree!        | CMT-001 |
      Then 操作成功
      And 留言的 parent 應為 "CMT-001"

    Example: parent 留言不存在無法建立
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Bob" 建立留言：
        | post     | content  | parent     |
        | POST-001 | Reply    | NONEXIST   |
      Then 操作失敗
      And 錯誤訊息應為 "parent comment not found"

    Example: parent 留言屬於不同文章無法建立
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title   | status  | comment_status |
        | POST-001 | Alice  | Post 1  | PUBLISH | open           |
        | POST-002 | Alice  | Post 2  | PUBLISH | open           |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  |
        | CMT-001 | POST-002 | Alice       | On post 2 | approve |
      When 用戶 "Bob" 建立留言：
        | post     | content         | parent  |
        | POST-001 | Cross reply     | CMT-001 |
      Then 操作失敗
      And 錯誤訊息應為 "parent comment does not belong to this post"

  # ==========================================================
  # 作者資訊欄位
  # ==========================================================

  Rule: 後置（作者資訊）- 匿名留言可提供 author_url

    Example: 匿名留言包含 author_url
      Given 系統允許匿名留言
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 未認證用戶建立留言：
        | post     | content   | author_name | author_email        | author_url            |
        | POST-001 | With URL  | Visitor     | visitor@example.com | https://example.com   |
      Then 操作成功
      And 留言的 author_url 應為 "https://example.com"

  # ==========================================================
  # 自訂中繼資料 (meta)
  # ==========================================================

  Rule: 後置（meta）- 可設定自訂中繼資料

    Example: 建立留言並設定 meta
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Bob" 建立留言，文章為 "POST-001"，內容為 "Meta comment"，meta 為 {"rating": "5"}
      Then 操作成功
      And 留言的 meta 應包含 "rating" 為 "5"

  # ==========================================================
  # 各角色建立留言
  # ==========================================================

  Rule: 後置（角色）- 所有認證角色都可建立留言

    Example: Administrator 可建立留言
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Admin" 建立留言，文章為 "POST-001"，內容為 "Admin comment"
      Then 操作成功
      And 留言的 status 應為 "approve"

    Example: Contributor 可建立留言
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下文章：
        | id       | author | title     | status  | comment_status |
        | POST-001 | Alice  | Test Post | PUBLISH | open           |
      When 用戶 "Dave" 建立留言，文章為 "POST-001"，內容為 "Contributor comment"
      Then 操作成功
      And 留言的 status 應為 "approve"

  # ==========================================================
  # 密碼保護文章的留言
  # ==========================================================

  Rule: 前置（密碼）- 密碼保護文章需提供密碼才能留言

    Example: 提供正確密碼可在密碼保護文章上留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  | comment_status |
        | POST-001 | Alice  | Protected Post | PUBLISH | secret123 | open           |
      When 用戶 "Bob" 建立留言，文章為 "POST-001"，內容為 "Unlocked!"，密碼為 "secret123"
      Then 操作成功

    Example: 未提供密碼無法在密碼保護文章上留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  | comment_status |
        | POST-001 | Alice  | Protected Post | PUBLISH | secret123 | open           |
      When 用戶 "Bob" 建立留言，文章為 "POST-001"，內容為 "Cannot access"
      Then 操作失敗
      And 錯誤訊息應為 "password required"
