Feature: BuildCategoryPaginatedResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
      When 系統組裝分類分頁回應，categoryIds ["CAT-001"]，page 1，per_page 101，orderby "name"，order "asc"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 預設分頁參數
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
      When 系統組裝分類分頁回應，categoryIds ["CAT-001"]，orderby "name"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果的 per_page 應為 10
      And 查詢結果的 page 應為 1

  Rule: 後置（狀態）- orderby 預設為 name 且 order 預設為 asc

    Example: 預設排序為 name asc
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Zebra      | 0      | 1     |
        | CAT-002 | Apple      | 0      | 3     |
      When 系統組裝分類分頁回應，categoryIds ["CAT-001", "CAT-002"]，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為 "CAT-002"
      And 查詢結果第 2 筆應為 "CAT-001"

  Rule: 後置（狀態）- orderby 為 count 時依關聯文章數量排序

    Example: 依關聯文章數量排序
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
        | CAT-002 | Science    | 0      | 10    |
      When 系統組裝分類分頁回應，categoryIds ["CAT-001", "CAT-002"]，orderby "count"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為 "CAT-002"
      And 查詢結果第 2 筆應為 "CAT-001"

  Rule: 後置（狀態）- 回應應包含符合條件的分類總筆數與總頁數

    Example: 回應包含 total 與 totalPages
      Given 系統中有以下分類：
        | id      | name  | parent | count |
        | CAT-001 | Cat 1 | 0      | 1     |
        | CAT-002 | Cat 2 | 0      | 2     |
        | CAT-003 | Cat 3 | 0      | 3     |
      When 系統組裝分類分頁回應，categoryIds ["CAT-001", "CAT-002", "CAT-003"]，page 1，per_page 2，orderby "name"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果的 total 應為 3
      And 查詢結果的 totalPages 應為 2

  Rule: 後置（狀態）- view context 每個分類回傳完整欄位

    Example: view context 完整欄位
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
      When 系統組裝分類分頁回應，categoryIds ["CAT-001"]，page 1，per_page 10，orderby "name"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "id"
      And 查詢結果第 1 筆應包含欄位 "name"
      And 查詢結果第 1 筆應包含欄位 "description"
      And 查詢結果第 1 筆應包含欄位 "count"
      And 查詢結果第 1 筆應包含欄位 "parent"
      And 查詢結果第 1 筆應包含欄位 "meta"

  Rule: 後置（狀態）- embed context 每個分類僅回傳精簡欄位

    Example: embed context 精簡欄位
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
      When 系統組裝分類分頁回應，categoryIds ["CAT-001"]，page 1，per_page 10，orderby "name"，order "asc"，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "id"
      And 查詢結果第 1 筆應包含欄位 "link"
      And 查詢結果第 1 筆應包含欄位 "name"
      And 查詢結果第 1 筆應包含欄位 "slug"
      And 查詢結果第 1 筆應包含欄位 "taxonomy"
      And 查詢結果第 1 筆不應包含欄位 "description"
      And 查詢結果第 1 筆不應包含欄位 "count"
      And 查詢結果第 1 筆不應包含欄位 "parent"
      And 查詢結果第 1 筆不應包含欄位 "meta"
