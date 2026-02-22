Feature: ApplyQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name   | role   |
      | Alice  | AUTHOR |
      | Bob    | AUTHOR |
    And 系統中有以下分類：
      | id     | name | slug |
      | CAT-01 | 技術 | tech |
    And 系統中有以下標籤：
      | id     | name   | slug   |
      | TAG-01 | NextJS | nextjs |

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 author 時結果僅包含該作者的文章

    Example: 篩選作者 Alice 的文章
      Given 系統中有以下文章：
        | postId   | author | status  |
        | POST-001 | Alice  | publish |
        | POST-002 | Bob    | publish |
      When 系統對文章集合套用查詢條件，author "Alice"，visibleStatuses ["publish"]
      Then 操作成功
      And 查詢結果應包含文章 "POST-001"
      And 查詢結果不應包含文章 "POST-002"

  Rule: 後置（狀態）- 指定 author_exclude 時結果排除該作者的文章

    Example: 排除作者 Bob 的文章
      Given 系統中有以下文章：
        | postId   | author | status  |
        | POST-001 | Alice  | publish |
        | POST-002 | Bob    | publish |
      When 系統對文章集合套用查詢條件，author_exclude "Bob"，visibleStatuses ["publish"]
      Then 操作成功
      And 查詢結果應包含文章 "POST-001"
      And 查詢結果不應包含文章 "POST-002"

  Rule: 後置（狀態）- 指定 categories 時結果僅包含關聯指定分類的文章

    Example: 篩選分類 CAT-01 的文章
      Given 系統中有以下文章：
        | postId   | categories | status  |
        | POST-001 | CAT-01     | publish |
        | POST-002 | 空         | publish |
      When 系統對文章集合套用查詢條件，categories ["CAT-01"]，visibleStatuses ["publish"]
      Then 操作成功
      And 查詢結果應包含文章 "POST-001"
      And 查詢結果不應包含文章 "POST-002"

  Rule: 後置（狀態）- 指定 search 時對 title、content、excerpt 進行全文搜尋

    Example: 全文搜尋 title
      Given 系統中有以下文章：
        | postId   | title        | status  |
        | POST-001 | Hello World  | publish |
        | POST-002 | Goodbye      | publish |
      When 系統對文章集合套用查詢條件，search "Hello"，visibleStatuses ["publish"]
      Then 操作成功
      And 查詢結果應包含文章 "POST-001"
      And 查詢結果不應包含文章 "POST-002"

  Rule: 後置（狀態）- 指定 slug 時結果僅包含指定 slug 的文章

    Example: 篩選 slug
      Given 系統中有以下文章：
        | postId   | slug         | status  |
        | POST-001 | my-post      | publish |
        | POST-002 | other-post   | publish |
      When 系統對文章集合套用查詢條件，slug "my-post"，visibleStatuses ["publish"]
      Then 操作成功
      And 查詢結果應包含文章 "POST-001"

  Rule: 後置（狀態）- sticky 為 true 時結果僅包含置頂文章

    Example: 篩選置頂文章
      Given 系統中有以下文章：
        | postId   | sticky | status  |
        | POST-001 | true   | publish |
        | POST-002 | false  | publish |
      When 系統對文章集合套用查詢條件，sticky true，visibleStatuses ["publish"]
      Then 操作成功
      And 查詢結果應包含文章 "POST-001"
      And 查詢結果不應包含文章 "POST-002"
