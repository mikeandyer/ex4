Feature: BuildPaginatedTagResponse

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有以下標籤：
        | id      | name       | slug       |
        | TAG-001 | Technology | technology |
      When 系統組裝分頁標籤回應，tagIds ["TAG-001"]，page 1，per_page 101，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 使用預設分頁參數
      Given 系統中有以下標籤：
        | id      | name       | slug       |
        | TAG-001 | Technology | technology |
        | TAG-002 | Science    | science    |
        | TAG-003 | Art        | art        |
      When 系統組裝分頁標籤回應，tagIds ["TAG-001","TAG-002","TAG-003"]，context "view"
      Then 操作成功
      And 查詢結果的 total 應為 3
      And 查詢結果的 total_pages 應為 1

  Rule: 後置（狀態）- orderby 預設為 name 且 order 預設為 asc

    Example: 預設依名稱升序排列
      Given 系統中有以下標籤：
        | id      | name       | slug       |
        | TAG-001 | Technology | technology |
        | TAG-002 | Art        | art        |
        | TAG-003 | Science    | science    |
      When 系統組裝分頁標籤回應，tagIds ["TAG-001","TAG-002","TAG-003"]，page 1，per_page 10，context "view"
      Then 操作成功
      And 查詢結果第 1 筆的 name 應為 "Art"
      And 查詢結果第 2 筆的 name 應為 "Science"
      And 查詢結果第 3 筆的 name 應為 "Technology"

  Rule: 後置（狀態）- orderby 為 count 時依文章數量排序

    Example: 依 count 降序排列
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
        | TAG-002 | Art        | art        | 10    |
        | TAG-003 | Science    | science    | 3     |
      When 系統組裝分頁標籤回應，tagIds ["TAG-001","TAG-002","TAG-003"]，page 1，per_page 10，orderby "count"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆的 name 應為 "Art"
      And 查詢結果第 2 筆的 name 應為 "Technology"
      And 查詢結果第 3 筆的 name 應為 "Science"

  Rule: 後置（狀態）- orderby 為 include 時結果依 include 陣列中的 ID 順序排列

    Example: 依 include 順序排列
      Given 系統中有以下標籤：
        | id      | name       | slug       |
        | TAG-001 | Technology | technology |
        | TAG-002 | Art        | art        |
        | TAG-003 | Science    | science    |
      When 系統組裝分頁標籤回應，tagIds ["TAG-003","TAG-001","TAG-002"]，page 1，per_page 10，orderby "include"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆的 id 應為 "TAG-003"
      And 查詢結果第 2 筆的 id 應為 "TAG-001"
      And 查詢結果第 3 筆的 id 應為 "TAG-002"

  Rule: 後置（狀態）- 指定 offset 時跳過前 N 筆後再依 per_page 取筆

    Example: offset 跳過前 2 筆
      Given 系統中有以下標籤：
        | id      | name       | slug       |
        | TAG-001 | Art        | art        |
        | TAG-002 | Music      | music      |
        | TAG-003 | Science    | science    |
        | TAG-004 | Technology | technology |
      When 系統組裝分頁標籤回應，tagIds ["TAG-001","TAG-002","TAG-003","TAG-004"]，page 1，per_page 10，offset 2，context "view"
      Then 操作成功
      And 查詢結果應包含 2 筆標籤

  Rule: 後置（狀態）- 回應應包含符合條件的標籤總筆數與總頁數

    Example: 分頁資訊正確
      Given 系統中有以下標籤：
        | id      | name       | slug       |
        | TAG-001 | Technology | technology |
        | TAG-002 | Science    | science    |
        | TAG-003 | Art        | art        |
        | TAG-004 | Music      | music      |
        | TAG-005 | History    | history    |
      When 系統組裝分頁標籤回應，tagIds ["TAG-001","TAG-002","TAG-003","TAG-004","TAG-005"]，page 1，per_page 2，context "view"
      Then 操作成功
      And 查詢結果的 total 應為 5
      And 查詢結果的 total_pages 應為 3

  Rule: 後置（狀態）- embed context 每個標籤僅回傳精簡欄位

    Example: embed context 精簡欄位
      Given 系統中有以下標籤：
        | id      | name       | slug       | description   | count | taxonomy |
        | TAG-001 | Technology | technology | Tech articles | 5     | post_tag |
      When 系統組裝分頁標籤回應，tagIds ["TAG-001"]，page 1，per_page 10，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含以下欄位：
        | field    | value      |
        | id       | TAG-001    |
        | name     | Technology |
        | slug     | technology |
        | taxonomy | post_tag   |
      And 查詢結果第 1 筆不應包含欄位 "description"
      And 查詢結果第 1 筆不應包含欄位 "count"
