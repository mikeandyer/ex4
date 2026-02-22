Feature: ApplyCommentQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 篩選參數為選填

    Example: 未提供篩選參數時回傳所有已核准留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | author |
        | COMMENT-001 | POST-001 | approve | Bob    |
        | COMMENT-002 | POST-001 | hold    | Alice  |
      When 系統對留言集合套用查詢條件，status "approve"
      Then 操作成功
      And 查詢結果應包含 "COMMENT-001"
      And 查詢結果不應包含 "COMMENT-002"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 預設僅回傳 status 為 approve 的留言

    Example: 預設僅回傳已核准留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | author |
        | COMMENT-001 | POST-001 | approve | Bob    |
        | COMMENT-002 | POST-001 | hold    | Alice  |
      When 系統對留言集合套用查詢條件，status "approve"
      Then 操作成功
      And 查詢結果應包含 "COMMENT-001"
      And 查詢結果不應包含 "COMMENT-002"

  Rule: 後置（狀態）- 指定 post 時結果僅包含該文章的留言

    Example: 篩選特定文章的留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有文章 "POST-002"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | author |
        | COMMENT-001 | POST-001 | approve | Bob    |
        | COMMENT-002 | POST-002 | approve | Bob    |
      When 系統對留言集合套用查詢條件，status "approve"，post "POST-001"
      Then 操作成功
      And 查詢結果應包含 "COMMENT-001"
      And 查詢結果不應包含 "COMMENT-002"

  Rule: 後置（狀態）- 指定 author 時結果僅包含該作者的留言

    Example: 篩選特定作者的留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | author |
        | COMMENT-001 | POST-001 | approve | Bob    |
        | COMMENT-002 | POST-001 | approve | Alice  |
      When 系統對留言集合套用查詢條件，status "approve"，author "Bob"
      Then 操作成功
      And 查詢結果應包含 "COMMENT-001"
      And 查詢結果不應包含 "COMMENT-002"

  Rule: 後置（狀態）- 指定 parent 為 0 時結果僅包含頂層留言

    Example: 篩選頂層留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | author | parent      |
        | COMMENT-001 | POST-001 | approve | Bob    | 0           |
        | COMMENT-002 | POST-001 | approve | Alice  | COMMENT-001 |
      When 系統對留言集合套用查詢條件，status "approve"，parent 0
      Then 操作成功
      And 查詢結果應包含 "COMMENT-001"
      And 查詢結果不應包含 "COMMENT-002"

  Rule: 後置（狀態）- 指定 search 時對留言內容進行全文搜尋

    Example: 搜尋留言內容
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | content       | author |
        | COMMENT-001 | POST-001 | approve | Great article | Bob    |
        | COMMENT-002 | POST-001 | approve | Needs work    | Alice  |
      When 系統對留言集合套用查詢條件，status "approve"，search "Great"
      Then 操作成功
      And 查詢結果應包含 "COMMENT-001"
      And 查詢結果不應包含 "COMMENT-002"

  Rule: 後置（狀態）- 指定 type 時結果僅包含指定類型的留言

    Example: 篩選 pingback 類型留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | type     | author |
        | COMMENT-001 | POST-001 | approve | comment  | Bob    |
        | COMMENT-002 | POST-001 | approve | pingback | Alice  |
      When 系統對留言集合套用查詢條件，status "approve"，type "pingback"
      Then 操作成功
      And 查詢結果應包含 "COMMENT-002"
      And 查詢結果不應包含 "COMMENT-001"

  Rule: 後置（狀態）- 指定 after 時結果僅包含該時間之後的留言

    Example: 篩選特定時間之後的留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | date                | author |
        | COMMENT-001 | POST-001 | approve | 2025-01-01T00:00:00 | Bob    |
        | COMMENT-002 | POST-001 | approve | 2025-06-01T00:00:00 | Alice  |
      When 系統對留言集合套用查詢條件，status "approve"，after "2025-03-01T00:00:00"
      Then 操作成功
      And 查詢結果應包含 "COMMENT-002"
      And 查詢結果不應包含 "COMMENT-001"

  Rule: 後置（狀態）- 指定 before 時結果僅包含該時間之前的留言

    Example: 篩選特定時間之前的留言
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | date                | author |
        | COMMENT-001 | POST-001 | approve | 2025-01-01T00:00:00 | Bob    |
        | COMMENT-002 | POST-001 | approve | 2025-06-01T00:00:00 | Alice  |
      When 系統對留言集合套用查詢條件，status "approve"，before "2025-03-01T00:00:00"
      Then 操作成功
      And 查詢結果應包含 "COMMENT-001"
      And 查詢結果不應包含 "COMMENT-002"
