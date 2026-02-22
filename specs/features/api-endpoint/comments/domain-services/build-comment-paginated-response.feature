Feature: BuildCommentPaginatedResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |
      | Bob   | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統組裝留言分頁回應，commentIds ["COMMENT-001"]，page 1，per_page 101，orderby "date"，order "desc"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 預設分頁參數
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"
      When 系統組裝留言分頁回應，commentIds ["COMMENT-001"]，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果的 per_page 應為 10
      And 查詢結果的 page 應為 1

  Rule: 後置（狀態）- orderby 預設為 date 且 order 預設為 desc

    Example: 預設排序為 date desc
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | date                | author |
        | COMMENT-001 | POST-001 | approve | 2025-01-01T00:00:00 | Bob    |
        | COMMENT-002 | POST-001 | approve | 2025-06-01T00:00:00 | Alice  |
      When 系統組裝留言分頁回應，commentIds ["COMMENT-001", "COMMENT-002"]，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為 "COMMENT-002"
      And 查詢結果第 2 筆應為 "COMMENT-001"

  Rule: 後置（狀態）- orderby 為 id 時依留言 ID 排序

    Example: 依留言 ID 排序
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | author |
        | COMMENT-001 | POST-001 | approve | Bob    |
        | COMMENT-002 | POST-001 | approve | Alice  |
      When 系統組裝留言分頁回應，commentIds ["COMMENT-001", "COMMENT-002"]，orderby "id"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為 "COMMENT-001"
      And 查詢結果第 2 筆應為 "COMMENT-002"

  Rule: 後置（狀態）- 回應應包含符合條件的留言總筆數與總頁數

    Example: 回應包含 total 與 totalPages
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有以下留言：
        | id          | post     | status  | author |
        | COMMENT-001 | POST-001 | approve | Bob    |
        | COMMENT-002 | POST-001 | approve | Alice  |
        | COMMENT-003 | POST-001 | approve | Bob    |
      When 系統組裝留言分頁回應，commentIds ["COMMENT-001", "COMMENT-002", "COMMENT-003"]，page 1，per_page 2，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果的 total 應為 3
      And 查詢結果的 totalPages 應為 2

  Rule: 後置（狀態）- view context 每則留言回傳標準欄位不含敏感欄位

    Example: view context 標準欄位
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統組裝留言分頁回應，commentIds ["COMMENT-001"]，page 1，per_page 10，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "id"
      And 查詢結果第 1 筆應包含欄位 "content.rendered"
      And 查詢結果第 1 筆不應包含欄位 "author_email"
      And 查詢結果第 1 筆不應包含欄位 "author_ip"
      And 查詢結果第 1 筆不應包含欄位 "content.raw"

  Rule: 後置（狀態）- edit context 每則留言回傳所有欄位含敏感欄位

    Example: edit context 完整欄位
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統組裝留言分頁回應，commentIds ["COMMENT-001"]，page 1，per_page 10，orderby "date"，order "desc"，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "author_email"
      And 查詢結果第 1 筆應包含欄位 "author_ip"
      And 查詢結果第 1 筆應包含欄位 "content.raw"

  Rule: 後置（狀態）- embed context 每則留言僅回傳精簡欄位

    Example: embed context 精簡欄位
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有留言 "COMMENT-001"，post "POST-001"，status "approve"，author "Bob"
      When 系統組裝留言分頁回應，commentIds ["COMMENT-001"]，page 1，per_page 10，orderby "date"，order "desc"，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "id"
      And 查詢結果第 1 筆應包含欄位 "author"
      And 查詢結果第 1 筆應包含欄位 "content.rendered"
      And 查詢結果第 1 筆不應包含欄位 "author_email"
      And 查詢結果第 1 筆不應包含欄位 "status"
      And 查詢結果第 1 筆不應包含欄位 "meta"
