Feature: 取得留言
  作為用戶
  我想要透過 ID 取得單一留言
  以便閱讀留言內容

  # 參考: https://developer.wordpress.org/rest-api/reference/comments/#retrieve-a-comment

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得已核准留言

    Example: 任何人可查看已核准留言（無需認證）
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content      | status  | type    |
        | CMT-001 | POST-001 | Bob         | Nice article | approve | comment |
      When 未認證用戶查詢留言 "CMT-001"
      Then 操作成功
      And 查詢結果應包含欄位 "author_name" 為 "Bob"
      And 查詢結果應包含欄位 "type" 為 "comment"
      And 查詢結果應包含欄位 "post" 為 "POST-001"
      And 查詢結果應包含欄位 "link" 不為空
      And 查詢結果的 content 應包含 rendered 欄位

    Example: 已認證用戶可查看已核准留言
      Given 用戶 "Charlie" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content      | status  |
        | CMT-001 | POST-001 | Bob         | Nice article | approve |
      When 用戶 "Charlie" 查詢留言 "CMT-001"
      Then 操作成功
      And 查詢結果應包含欄位 "author_name" 為 "Bob"

  Rule: 前置（存在性）- 留言不存在回傳 404

    Example: 查詢不存在的留言
      When 未認證用戶查詢留言 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳 rendered 欄位，隱藏敏感資訊

    Example: view context 不包含 author_email 和 author_ip
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | author_email      | content  | status  |
        | CMT-001 | POST-001 | Bob         | bob@example.com   | Hello    | approve |
      When 未認證用戶查詢留言 "CMT-001"，context 為 "view"
      Then 操作成功
      And 查詢結果的 content 應包含 rendered 欄位
      And 查詢結果的 content 不應包含 raw 欄位
      And 查詢結果不應包含欄位 "author_email"
      And 查詢結果不應包含欄位 "author_ip"

  Rule: 後置（context）- edit context 回傳所有欄位含 raw

    Example: edit context 包含 raw 和敏感欄位
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | author_email      | content  | status  |
        | CMT-001 | POST-001 | Bob         | bob@example.com   | Hello    | approve |
      When 用戶 "Charlie" 查詢留言 "CMT-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 content 應包含 raw 欄位
      And 查詢結果應包含欄位 "author_email" 為 "bob@example.com"
      And 查詢結果應包含欄位 "author_ip"

  Rule: 前置（context）- edit context 需 Editor+ 認證

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content  | status  |
        | CMT-001 | POST-001 | Bob         | Hello    | approve |
      When 未認證用戶查詢留言 "CMT-001"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Author 無法使用 edit context 查看留言
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content  | status  |
        | CMT-001 | POST-001 | Bob         | Hello    | approve |
      When 用戶 "Alice" 查詢留言 "CMT-001"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content  | status  |
        | CMT-001 | POST-001 | Bob         | Hello    | approve |
      When 未認證用戶查詢留言 "CMT-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "author_name"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "type"
      And 查詢結果不應包含欄位 "author_email"
      And 查詢結果不應包含欄位 "status"

  # ==========================================================
  # 非核准留言權限
  # ==========================================================

  Rule: 前置（權限）- 非核准留言僅 Editor+ 可查看

    Example: Editor 可查看 hold 狀態的留言
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content      | status |
        | CMT-001 | POST-001 | Bob         | Pending one  | hold   |
      When 用戶 "Charlie" 查詢留言 "CMT-001"
      Then 操作成功
      And 查詢結果應包含欄位 "author_name" 為 "Bob"

    Example: Editor 可查看 spam 狀態的留言
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status |
        | CMT-001 | POST-001 | Spammer     | Buy now!!! | spam   |
      When 用戶 "Charlie" 查詢留言 "CMT-001"
      Then 操作成功

    Example: Editor 可查看 trash 狀態的留言
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content       | status |
        | CMT-001 | POST-001 | Bob         | Trashed one   | trash  |
      When 用戶 "Charlie" 查詢留言 "CMT-001"
      Then 操作成功

    Example: 未認證用戶無法查看 hold 留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content      | status |
        | CMT-001 | POST-001 | Bob         | Pending one  | hold   |
      When 未認證用戶查詢留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

    Example: Author 無法查看 hold 狀態的留言
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content      | status |
        | CMT-001 | POST-001 | Bob         | Pending one  | hold   |
      When 用戶 "Alice" 查詢留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

    Example: Subscriber 無法查看 spam 留言
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status |
        | CMT-001 | POST-001 | Spammer     | Buy now!!! | spam   |
      When 用戶 "Bob" 查詢留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "comment not found"

  # ==========================================================
  # 密碼保護文章的留言
  # ==========================================================

  Rule: 前置（密碼）- 密碼保護文章的留言需提供文章密碼

    Example: 提供正確密碼可查看密碼保護文章的留言
      Given 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-001 | Alice  | Protected Post | PUBLISH | secret123 |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Nice post   | approve |
      When 未認證用戶查詢留言 "CMT-001"，密碼為 "secret123"
      Then 操作成功
      And 查詢結果應包含欄位 "author_name" 為 "Bob"

    Example: 未提供密碼無法查看密碼保護文章的留言
      Given 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-001 | Alice  | Protected Post | PUBLISH | secret123 |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Nice post   | approve |
      When 未認證用戶查詢留言 "CMT-001"
      Then 操作失敗
      And 錯誤訊息應為 "password required"

    Example: 密碼錯誤無法查看密碼保護文章的留言
      Given 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-001 | Alice  | Protected Post | PUBLISH | secret123 |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Nice post   | approve |
      When 未認證用戶查詢留言 "CMT-001"，密碼為 "wrong"
      Then 操作失敗
      And 錯誤訊息應為 "incorrect password"

    Example: Editor 無需密碼即可查看密碼保護文章的留言
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-001 | Alice  | Protected Post | PUBLISH | secret123 |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Nice post   | approve |
      When 用戶 "Charlie" 查詢留言 "CMT-001"
      Then 操作成功
      And 查詢結果應包含欄位 "author_name" 為 "Bob"

  # ==========================================================
  # 串聯留言回應
  # ==========================================================

  Rule: 後置（串聯）- 回應中包含 parent 欄位

    Example: 串聯留言回應包含 parent ID
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | parent  | status  |
        | CMT-001 | POST-001 | Alice       | Original  | 0       | approve |
        | CMT-002 | POST-001 | Bob         | Reply     | CMT-001 | approve |
      When 未認證用戶查詢留言 "CMT-002"
      Then 操作成功
      And 查詢結果應包含欄位 "parent" 為 "CMT-001"
