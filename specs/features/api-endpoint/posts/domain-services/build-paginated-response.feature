Feature: BuildPaginatedResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有文章 ID 集合 ["POST-001", "POST-002"]
      When 系統對文章集合執行分頁，page 1，per_page 101，orderby "date"，order "desc"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  Rule: 前置（參數）- orderby 為 relevance 時必須同時提供 search 參數

    Example: orderby relevance 未提供 search 時操作失敗
      Given 系統中有文章 ID 集合 ["POST-001", "POST-002"]
      When 系統對文章集合執行分頁，page 1，per_page 10，orderby "relevance"，order "desc"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "orderby relevance requires search parameter"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設為 10

    Example: 未指定 per_page 時預設為 10
      Given 系統中有 15 篇文章，ID 為 POST-001 至 POST-015
      When 系統對文章集合執行分頁，page 1，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 分頁結果的 per_page 應為 10
      And 分頁結果應包含 10 篇文章

  Rule: 後置（狀態）- page 預設為 1

    Example: 未指定 page 時預設為 1
      Given 系統中有 15 篇文章
      When 系統對文章集合執行分頁，per_page 10，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 分頁結果的 page 應為 1

  Rule: 後置（狀態）- orderby 預設為 date，order 預設為 desc

    Example: 未指定排序時預設為 date desc
      Given 系統中有文章 ID 集合 ["POST-001", "POST-002", "POST-003"]
      When 系統對文章集合執行分頁，page 1，per_page 10，context "view"
      Then 操作成功
      And 分頁結果的 orderby 應為 "date"
      And 分頁結果的 order 應為 "desc"

  Rule: 後置（狀態）- 回應應包含符合條件的文章總筆數

    Example: 分頁結果包含 total
      Given 系統中有 25 篇文章
      When 系統對文章集合執行分頁，page 1，per_page 10，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 分頁結果的 total 應為 25

  Rule: 後置（狀態）- 回應應包含總頁數

    Example: 分頁結果包含 totalPages
      Given 系統中有 25 篇文章
      When 系統對文章集合執行分頁，page 1，per_page 10，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 分頁結果的 totalPages 應為 3

  Rule: 後置（狀態）- view context 每篇文章回傳 rendered 欄位

    Example: view context 過濾欄位
      Given 系統中有文章 ID 集合 ["POST-001"]
      When 系統對文章集合執行分頁，page 1，per_page 10，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 分頁結果第一篇文章應包含欄位 "title"
      And 分頁結果第一篇文章不應包含欄位 "content.raw"
