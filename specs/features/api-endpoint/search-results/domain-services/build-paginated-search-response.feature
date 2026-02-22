Feature: BuildPaginatedSearchResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- page 與 per_page 必須為合理的分頁參數

    Example: 超出頁碼範圍時回傳空陣列
      Given 搜尋結果集合包含 3 筆項目：
        | id       |
        | POST-001 |
        | POST-002 |
        | POST-003 |
      When 系統組裝分頁搜尋回應，searchResultIds ["POST-001","POST-002","POST-003"]，page 2，per_page 10，context "view"
      Then 操作成功
      And 查詢結果應為空陣列

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回應應包含符合條件的總筆數與總頁數

    Example: 3 筆結果分頁資訊正確
      Given 搜尋結果集合包含 3 筆項目：
        | id       |
        | POST-001 |
        | POST-002 |
        | POST-003 |
      When 系統組裝分頁搜尋回應，searchResultIds ["POST-001","POST-002","POST-003"]，page 1，per_page 2，context "view"
      Then 操作成功
      And 查詢結果的 total 應為 3
      And 查詢結果的 total_pages 應為 2

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 使用預設分頁參數
      Given 搜尋結果集合包含 3 筆項目：
        | id       |
        | POST-001 |
        | POST-002 |
        | POST-003 |
      When 系統組裝分頁搜尋回應，searchResultIds ["POST-001","POST-002","POST-003"]，context "view"
      Then 操作成功
      And 查詢結果的 total 應為 3
      And 查詢結果的 total_pages 應為 1

  Rule: 後置（狀態）- view context 每筆結果應回傳完整欄位

    Example: view context 回傳 id、title、url、type、subtype
      Given 搜尋結果集合包含以下項目：
        | id       | title           | url                  | type | subtype |
        | POST-001 | WordPress Guide | /wordpress-guide     | post | post    |
      When 系統組裝分頁搜尋回應，searchResultIds ["POST-001"]，page 1，per_page 10，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含以下欄位：
        | field   | value            |
        | id      | POST-001         |
        | title   | WordPress Guide  |
        | url     | /wordpress-guide |
        | type    | post             |
        | subtype | post             |

  Rule: 後置（狀態）- embed context 每筆結果僅回傳精簡欄位

    Example: embed context 僅回傳 id、title、url
      Given 搜尋結果集合包含以下項目：
        | id       | title           | url                  | type | subtype |
        | POST-001 | WordPress Guide | /wordpress-guide     | post | post    |
      When 系統組裝分頁搜尋回應，searchResultIds ["POST-001"]，page 1，per_page 10，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含以下欄位：
        | field | value            |
        | id    | POST-001         |
        | title | WordPress Guide  |
        | url   | /wordpress-guide |
      And 查詢結果第 1 筆不應包含欄位 "type"
      And 查詢結果第 1 筆不應包含欄位 "subtype"
