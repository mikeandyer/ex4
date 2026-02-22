Feature: BuildMediaPaginatedResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- perPage 不得超過 100

    Example: perPage 超過 100 時操作失敗
      When 系統組裝媒體分頁回應，perPage 101，page 1，orderby "date"，order "desc"
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- perPage 預設為 10 且 page 預設為 1

    Example: 未指定分頁參數時使用預設值
      Given 系統中有 15 筆媒體
      When 系統組裝媒體分頁回應
      Then 操作成功
      And 查詢結果應包含 10 筆媒體
      And 查詢結果的總筆數應為 15
      And 查詢結果的總頁數應為 2

  Rule: 後置（狀態）- orderby 預設為 date 且 order 預設為 desc

    Example: 預設依上傳日期降序排列
      Given 系統中有媒體 "MEDIA-001"，file "old.jpg"，作者 "Alice"，上傳日期 "2025-01-01T00:00:00"
      And 系統中有媒體 "MEDIA-002"，file "new.jpg"，作者 "Alice"，上傳日期 "2025-06-01T00:00:00"
      When 系統組裝媒體分頁回應
      Then 操作成功
      And 查詢結果第 1 筆應為 Media "MEDIA-002"
      And 查詢結果第 2 筆應為 Media "MEDIA-001"

  Rule: 後置（狀態）- 指定 offset 時跳過前 N 筆

    Example: 指定 offset 跳過前 2 筆
      Given 系統中有 5 筆媒體
      When 系統組裝媒體分頁回應，offset 2，perPage 10
      Then 操作成功
      And 查詢結果應包含 3 筆媒體

  Rule: 後置（狀態）- orderby 為 title 時依標題排序

    Example: orderby title 依標題升序排列
      Given 系統中有媒體 "MEDIA-001"，file "banana.jpg"，作者 "Alice"，title "Banana"
      And 系統中有媒體 "MEDIA-002"，file "apple.jpg"，作者 "Alice"，title "Apple"
      When 系統組裝媒體分頁回應，orderby "title"，order "asc"
      Then 操作成功
      And 查詢結果第 1 筆應為 Media "MEDIA-002"
      And 查詢結果第 2 筆應為 Media "MEDIA-001"

  Rule: 後置（狀態）- orderby 為 include 時結果依 include 陣列順序排列

    Example: orderby include 時依指定順序排列
      Given 系統中有媒體 "MEDIA-001"，file "a.jpg"，作者 "Alice"
      And 系統中有媒體 "MEDIA-002"，file "b.jpg"，作者 "Alice"
      And 系統中有媒體 "MEDIA-003"，file "c.jpg"，作者 "Alice"
      When 系統組裝媒體分頁回應，include ["MEDIA-003", "MEDIA-001", "MEDIA-002"]，orderby "include"
      Then 操作成功
      And 查詢結果第 1 筆應為 Media "MEDIA-003"
      And 查詢結果第 2 筆應為 Media "MEDIA-001"
      And 查詢結果第 3 筆應為 Media "MEDIA-002"

  Rule: 後置（狀態）- 回應包含符合條件的媒體總筆數與總頁數

    Example: 指定 perPage 為 3 時計算正確的總頁數
      Given 系統中有 10 筆媒體
      When 系統組裝媒體分頁回應，perPage 3，page 1
      Then 操作成功
      And 查詢結果應包含 3 筆媒體
      And 查詢結果的總筆數應為 10
      And 查詢結果的總頁數應為 4
