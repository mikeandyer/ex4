Feature: 留言列表
  作為用戶
  我想要查詢留言列表
  以便瀏覽文章上的所有留言

  # 參考: https://developer.wordpress.org/rest-api/reference/comments/#list-comments

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回已核准留言，依日期降序，每頁 10 筆

    Example: 未認證用戶查詢留言列表，僅返回已核准留言
      Given 系統中有以下文章：
        | id       | author | title      | status  |
        | POST-001 | Alice  | Test Post  | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content        | status  | date                 |
        | CMT-001 | POST-001 | Alice       | Approved one   | approve | 2026-01-01T10:00:00  |
        | CMT-002 | POST-001 | Bob         | Pending one    | hold    | 2026-01-02T10:00:00  |
        | CMT-003 | POST-001 | Charlie     | Approved two   | approve | 2026-01-03T10:00:00  |
        | CMT-004 | POST-001 | Dave        | Spam comment   | spam    | 2026-01-04T10:00:00  |
      When 未認證用戶查詢留言列表
      Then 操作成功
      And 查詢結果應包含 2 則留言
      And 第 1 則留言的 author_name 應為 "Charlie"
      And 第 2 則留言的 author_name 應為 "Alice"

  # ==========================================================
  # 分頁 (page, per_page, offset)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有 15 則已核准留言屬於文章 "POST-001"
      When 未認證用戶查詢留言列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 則留言
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有 15 則已核准留言屬於文章 "POST-001"
      When 未認證用戶查詢留言列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 則留言

    Example: 預設每頁 10 筆
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有 15 則已核准留言屬於文章 "POST-001"
      When 未認證用戶查詢留言列表
      Then 操作成功
      And 查詢結果應包含 10 則留言

    Example: per_page 最大值為 100
      When 未認證用戶查詢留言列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 依文章篩選 (post)
  # ==========================================================

  Rule: 後置（篩選）- 支援依文章篩選留言

    Example: 依文章篩選留言
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Post 1  | PUBLISH |
        | POST-002 | Alice  | Post 2  | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content       | status  |
        | CMT-001 | POST-001 | Bob         | Comment on 1  | approve |
        | CMT-002 | POST-002 | Bob         | Comment on 2  | approve |
        | CMT-003 | POST-001 | Charlie     | Another on 1  | approve |
      When 未認證用戶查詢留言列表，篩選文章為 "POST-001"
      Then 操作成功
      And 查詢結果應包含 2 則留言

    Example: 篩選多篇文章的留言
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Post 1  | PUBLISH |
        | POST-002 | Alice  | Post 2  | PUBLISH |
        | POST-003 | Alice  | Post 3  | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content       | status  |
        | CMT-001 | POST-001 | Bob         | Comment on 1  | approve |
        | CMT-002 | POST-002 | Bob         | Comment on 2  | approve |
        | CMT-003 | POST-003 | Bob         | Comment on 3  | approve |
      When 未認證用戶查詢留言列表，篩選文章為 ["POST-001", "POST-002"]
      Then 操作成功
      And 查詢結果應包含 2 則留言

  # ==========================================================
  # 依作者篩選 (author, author_exclude, author_email)
  # ==========================================================

  Rule: 後置（篩選）- 支援依作者篩選與排除

    Example: 依作者 ID 篩選留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author | author_name | content     | status  |
        | CMT-001 | POST-001 | Alice  | Alice       | Alice says  | approve |
        | CMT-002 | POST-001 | Bob    | Bob         | Bob says    | approve |
        | CMT-003 | POST-001 | Alice  | Alice       | Alice again | approve |
      When 未認證用戶查詢留言列表，篩選作者為 "Alice"
      Then 操作成功
      And 查詢結果應包含 2 則留言

    Example: 排除指定作者
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author | author_name | content     | status  |
        | CMT-001 | POST-001 | Alice  | Alice       | Alice says  | approve |
        | CMT-002 | POST-001 | Bob    | Bob         | Bob says    | approve |
      When 未認證用戶查詢留言列表，排除作者 "Alice"
      Then 操作成功
      And 查詢結果應包含 1 則留言
      And 第 1 則留言的 author_name 應為 "Bob"

    Example: 依作者 Email 篩選留言（需認證 Editor+）
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | author_email       | content   | status  |
        | CMT-001 | POST-001 | Visitor     | visitor@example.com | Hello     | approve |
        | CMT-002 | POST-001 | Other       | other@example.com   | World     | approve |
      When 用戶 "Charlie" 查詢留言列表，篩選 author_email 為 "visitor@example.com"
      Then 操作成功
      And 查詢結果應包含 1 則留言

  # ==========================================================
  # 依狀態篩選 (status) — 需認證 Editor+
  # ==========================================================

  Rule: 前置（權限）- 依狀態篩選需 Editor+ 認證

    Example: Editor 可篩選 hold 狀態的留言
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | status  |
        | CMT-001 | POST-001 | Bob         | Approved    | approve |
        | CMT-002 | POST-001 | Charlie     | Pending     | hold    |
        | CMT-003 | POST-001 | Dave        | Also pend   | hold    |
      When 用戶 "Charlie" 查詢留言列表，篩選狀態為 "hold"
      Then 操作成功
      And 查詢結果應包含 2 則留言

    Example: Editor 可篩選 spam 留言
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content      | status  |
        | CMT-001 | POST-001 | Spammer     | Buy now!!!   | spam    |
        | CMT-002 | POST-001 | Bob         | Good post    | approve |
      When 用戶 "Charlie" 查詢留言列表，篩選狀態為 "spam"
      Then 操作成功
      And 查詢結果應包含 1 則留言

    Example: 未認證用戶無法篩選 hold 狀態
      When 未認證用戶查詢留言列表，篩選狀態為 "hold"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Author 無法篩選 hold 狀態（需 moderate_comments 能力）
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢留言列表，篩選狀態為 "hold"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援留言內容搜尋

    Example: 依關鍵字搜尋留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content                  | status  |
        | CMT-001 | POST-001 | Bob         | Great tutorial on NextJS | approve |
        | CMT-002 | POST-001 | Charlie     | I love React             | approve |
        | CMT-003 | POST-001 | Dave        | NextJS is awesome        | approve |
      When 未認證用戶查詢留言列表，搜尋 "NextJS"
      Then 操作成功
      And 查詢結果應包含 2 則留言

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依日期升序排列
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  | date                 |
        | CMT-001 | POST-001 | Alice       | First     | approve | 2026-01-01T10:00:00  |
        | CMT-002 | POST-001 | Bob         | Second    | approve | 2026-01-02T10:00:00  |
        | CMT-003 | POST-001 | Charlie     | Third     | approve | 2026-01-03T10:00:00  |
      When 未認證用戶查詢留言列表，排序為 "date" 順序為 "asc"
      Then 操作成功
      And 第 1 則留言的 author_name 應為 "Alice"
      And 第 2 則留言的 author_name 應為 "Bob"
      And 第 3 則留言的 author_name 應為 "Charlie"

    Example: 依 ID 降序排列
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  |
        | CMT-001 | POST-001 | Alice       | First     | approve |
        | CMT-002 | POST-001 | Bob         | Second    | approve |
        | CMT-003 | POST-001 | Charlie     | Third     | approve |
      When 未認證用戶查詢留言列表，排序為 "id" 順序為 "desc"
      Then 操作成功
      And 第 1 則留言的 author_name 應為 "Charlie"
      And 第 2 則留言的 author_name 應為 "Bob"
      And 第 3 則留言的 author_name 應為 "Alice"

  # ==========================================================
  # 串聯留言篩選 (parent)
  # ==========================================================

  Rule: 後置（篩選）- 支援依父留言篩選

    Example: 篩選頂層留言（parent=0）
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content     | parent | status  |
        | CMT-001 | POST-001 | Alice       | Top level   | 0      | approve |
        | CMT-002 | POST-001 | Bob         | Reply to 1  | CMT-001| approve |
        | CMT-003 | POST-001 | Charlie     | Top level 2 | 0      | approve |
      When 未認證用戶查詢留言列表，篩選 parent 為 0
      Then 操作成功
      And 查詢結果應包含 2 則留言

    Example: 篩選指定留言的子留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content       | parent  | status  |
        | CMT-001 | POST-001 | Alice       | Top level     | 0       | approve |
        | CMT-002 | POST-001 | Bob         | Reply to 1    | CMT-001 | approve |
        | CMT-003 | POST-001 | Charlie     | Also reply    | CMT-001 | approve |
        | CMT-004 | POST-001 | Dave        | Different top | 0       | approve |
      When 未認證用戶查詢留言列表，篩選 parent 為 "CMT-001"
      Then 操作成功
      And 查詢結果應包含 2 則留言

  # ==========================================================
  # 日期範圍篩選 (after, before)
  # ==========================================================

  Rule: 後置（日期篩選）- 支援日期範圍篩選

    Example: 篩選指定日期之後的留言
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content | status  | date                 |
        | CMT-001 | POST-001 | Alice       | Old     | approve | 2026-01-01T10:00:00  |
        | CMT-002 | POST-001 | Bob         | Mid     | approve | 2026-01-15T10:00:00  |
        | CMT-003 | POST-001 | Charlie     | New     | approve | 2026-02-01T10:00:00  |
      When 未認證用戶查詢留言列表，after 為 "2026-01-10T00:00:00"
      Then 操作成功
      And 查詢結果應包含 2 則留言

    Example: 組合 after 和 before 篩選日期範圍
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content | status  | date                 |
        | CMT-001 | POST-001 | Alice       | Old     | approve | 2026-01-01T10:00:00  |
        | CMT-002 | POST-001 | Bob         | Mid     | approve | 2026-01-15T10:00:00  |
        | CMT-003 | POST-001 | Charlie     | New     | approve | 2026-02-01T10:00:00  |
      When 未認證用戶查詢留言列表，after 為 "2026-01-10T00:00:00"，before 為 "2026-01-20T00:00:00"
      Then 操作成功
      And 查詢結果應包含 1 則留言
      And 第 1 則留言的 author_name 應為 "Bob"

  # ==========================================================
  # Include / Exclude 留言 ID
  # ==========================================================

  Rule: 後置（篩選）- 支援依留言 ID 包含與排除

    Example: 僅包含指定留言 ID
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  |
        | CMT-001 | POST-001 | Alice       | Comment 1 | approve |
        | CMT-002 | POST-001 | Bob         | Comment 2 | approve |
        | CMT-003 | POST-001 | Charlie     | Comment 3 | approve |
      When 未認證用戶查詢留言列表，include 為 ["CMT-001", "CMT-003"]
      Then 操作成功
      And 查詢結果應包含 2 則留言

    Example: 排除指定留言 ID
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content   | status  |
        | CMT-001 | POST-001 | Alice       | Comment 1 | approve |
        | CMT-002 | POST-001 | Bob         | Comment 2 | approve |
        | CMT-003 | POST-001 | Charlie     | Comment 3 | approve |
      When 未認證用戶查詢留言列表，exclude 為 ["CMT-002"]
      Then 操作成功
      And 查詢結果應包含 2 則留言

  # ==========================================================
  # 密碼保護文章的留言
  # ==========================================================

  Rule: 前置（密碼）- 密碼保護文章的留言需提供密碼

    Example: 提供正確密碼可查詢密碼保護文章的留言
      Given 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-001 | Alice  | Protected Post | PUBLISH | secret123 |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | Nice post  | approve |
      When 未認證用戶查詢留言列表，篩選文章為 "POST-001"，密碼為 "secret123"
      Then 操作成功
      And 查詢結果應包含 1 則留言

    Example: 未提供密碼無法查詢密碼保護文章的留言
      Given 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-001 | Alice  | Protected Post | PUBLISH | secret123 |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | status  |
        | CMT-001 | POST-001 | Bob         | Nice post  | approve |
      When 未認證用戶查詢留言列表，篩選文章為 "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "password required"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 前置（context）- edit context 需 Editor+ 認證

    Example: 未認證用戶無法使用 edit context 查詢留言列表
      When 未認證用戶查詢留言列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢留言列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | author_email      | content  | status  |
        | CMT-001 | POST-001 | Bob         | bob@example.com   | Hello    | approve |
      When 用戶 "Charlie" 查詢留言列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 則留言應包含 author_email 欄位

    Example: Author 無法使用 edit context 查詢留言列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢留言列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 留言類型篩選 (type)
  # ==========================================================

  Rule: 後置（篩選）- 支援依留言類型篩選

    Example: 依留言類型篩選
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下留言：
        | id      | post     | author_name | content    | type      | status  |
        | CMT-001 | POST-001 | Bob         | A comment  | comment   | approve |
        | CMT-002 | POST-001 | System      | A pingback | pingback  | approve |
      When 未認證用戶查詢留言列表，篩選類型為 "comment"
      Then 操作成功
      And 查詢結果應包含 1 則留言
      And 第 1 則留言的 type 應為 "comment"
