Feature: BuildPaginatedResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有以下區塊：
        | id        | title   | status  | author |
        | BLOCK-001 | Block 1 | publish | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001"]，page 1，per_page 101，orderby "date"，order "desc"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  Rule: 前置（參數）- orderby 為 relevance 時必須同時提供 search 參數

    Example: orderby 為 relevance 但未提供 search 時操作失敗
      Given 系統中有以下區塊：
        | id        | title   | status  | author |
        | BLOCK-001 | Block 1 | publish | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001"]，page 1，per_page 10，orderby "relevance"，order "desc"，context "view"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 預設分頁參數
      Given 系統中有以下區塊：
        | id        | title   | status  | author |
        | BLOCK-001 | Block 1 | publish | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001"]，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果的 per_page 應為 10
      And 查詢結果的 page 應為 1

  Rule: 後置（狀態）- orderby 預設為 date 且 order 預設為 desc

    Example: 預設排序為 date desc
      Given 系統中有以下區塊：
        | id        | title   | status  | date                | author |
        | BLOCK-001 | Block A | publish | 2025-01-01T00:00:00 | Alice  |
        | BLOCK-002 | Block B | publish | 2025-06-01T00:00:00 | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001", "BLOCK-002"]，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為 "BLOCK-002"
      And 查詢結果第 2 筆應為 "BLOCK-001"

  Rule: 後置（狀態）- orderby 為 title 時依標題排序

    Example: 依標題排序
      Given 系統中有以下區塊：
        | id        | title   | status  | author |
        | BLOCK-001 | Zebra   | publish | Alice  |
        | BLOCK-002 | Apple   | publish | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001", "BLOCK-002"]，orderby "title"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為 "BLOCK-002"
      And 查詢結果第 2 筆應為 "BLOCK-001"

  Rule: 後置（狀態）- 回應應包含符合條件的區塊總筆數與總頁數

    Example: 回應包含 total 與 totalPages
      Given 系統中有以下區塊：
        | id        | title   | status  | author |
        | BLOCK-001 | Block 1 | publish | Alice  |
        | BLOCK-002 | Block 2 | publish | Alice  |
        | BLOCK-003 | Block 3 | publish | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001", "BLOCK-002", "BLOCK-003"]，page 1，per_page 2，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果的 total 應為 3
      And 查詢結果的 totalPages 應為 2

  Rule: 後置（狀態）- view context 每個區塊回傳 rendered 欄位不含 raw

    Example: view context 欄位過濾
      Given 系統中有以下區塊：
        | id        | title   | status  | author |
        | BLOCK-001 | Block 1 | publish | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001"]，page 1，per_page 10，orderby "date"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "title.rendered"
      And 查詢結果第 1 筆不應包含欄位 "title.raw"
      And 查詢結果第 1 筆不應包含欄位 "password"

  Rule: 後置（狀態）- edit context 每個區塊回傳所有欄位含 raw

    Example: edit context 完整欄位
      Given 系統中有以下區塊：
        | id        | title   | status  | author |
        | BLOCK-001 | Block 1 | publish | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001"]，page 1，per_page 10，orderby "date"，order "desc"，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "title.raw"
      And 查詢結果第 1 筆應包含欄位 "content.raw"

  Rule: 後置（狀態）- embed context 每個區塊僅回傳精簡欄位

    Example: embed context 精簡欄位
      Given 系統中有以下區塊：
        | id        | title   | status  | author |
        | BLOCK-001 | Block 1 | publish | Alice  |
      When 系統組裝區塊分頁回應，blockIds ["BLOCK-001"]，page 1，per_page 10，orderby "date"，order "desc"，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "id"
      And 查詢結果第 1 筆應包含欄位 "date"
      And 查詢結果第 1 筆應包含欄位 "slug"
      And 查詢結果第 1 筆應包含欄位 "type"
      And 查詢結果第 1 筆應包含欄位 "link"
      And 查詢結果第 1 筆應包含欄位 "title.rendered"
      And 查詢結果第 1 筆不應包含欄位 "content"
