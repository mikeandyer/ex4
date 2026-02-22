Feature: ApplyTagQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 各篩選參數皆為選填

    Example: 無任何篩選條件時回傳所有標籤
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
        | TAG-002 | Science    | science    | 3     |
        | TAG-003 | Art        | art        | 0     |
      When 系統對標籤集合套用查詢篩選
      Then 操作成功
      And 查詢結果應包含 3 筆標籤

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 search 時結果僅包含名稱符合關鍵字的標籤

    Example: search 篩選符合名稱的標籤
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
        | TAG-002 | Science    | science    | 3     |
      When 系統對標籤集合套用查詢篩選，search "Tech"
      Then 操作成功
      And 查詢結果應包含 1 筆標籤
      And 查詢結果第 1 筆的 id 應為 "TAG-001"

  Rule: 後置（狀態）- 指定 include 時結果僅包含指定 ID 的標籤

    Example: include 篩選僅回傳指定 ID
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
        | TAG-002 | Science    | science    | 3     |
        | TAG-003 | Art        | art        | 0     |
      When 系統對標籤集合套用查詢篩選，include ["TAG-001","TAG-003"]
      Then 操作成功
      And 查詢結果應包含 2 筆標籤

  Rule: 後置（狀態）- 指定 exclude 時結果排除指定 ID 的標籤

    Example: exclude 篩選排除指定 ID
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
        | TAG-002 | Science    | science    | 3     |
        | TAG-003 | Art        | art        | 0     |
      When 系統對標籤集合套用查詢篩選，exclude ["TAG-002"]
      Then 操作成功
      And 查詢結果應包含 2 筆標籤

  Rule: 後置（狀態）- 指定 slug 時結果僅包含指定 slug 的標籤

    Example: slug 篩選僅回傳指定 slug
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
        | TAG-002 | Science    | science    | 3     |
      When 系統對標籤集合套用查詢篩選，slug "science"
      Then 操作成功
      And 查詢結果應包含 1 筆標籤
      And 查詢結果第 1 筆的 id 應為 "TAG-002"

  Rule: 後置（狀態）- hide_empty 為 true 時結果僅包含 count 大於 0 的標籤

    Example: hide_empty 為 true 時隱藏空標籤
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
        | TAG-002 | Science    | science    | 0     |
      When 系統對標籤集合套用查詢篩選，hide_empty true
      Then 操作成功
      And 查詢結果應包含 1 筆標籤
      And 查詢結果第 1 筆的 id 應為 "TAG-001"

  Rule: 後置（狀態）- hide_empty 為 false 時回傳所有標籤含空標籤

    Example: hide_empty 為 false 時包含空標籤
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
        | TAG-002 | Science    | science    | 0     |
      When 系統對標籤集合套用查詢篩選，hide_empty false
      Then 操作成功
      And 查詢結果應包含 2 筆標籤

  Rule: 後置（狀態）- 指定 post 時結果僅包含與該文章關聯的標籤

    Example: post 篩選僅回傳關聯標籤
      Given 系統中有文章 "POST-001"，status "publish"
      And 文章 "POST-001" 關聯標籤 "TAG-001"
      And 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 1     |
        | TAG-002 | Science    | science    | 3     |
      When 系統對標籤集合套用查詢篩選，post "POST-001"
      Then 操作成功
      And 查詢結果應包含 1 筆標籤
      And 查詢結果第 1 筆的 id 應為 "TAG-001"

  Rule: 後置（狀態）- 搜尋無結果時回傳空陣列

    Example: 無匹配標籤時回傳空陣列
      Given 系統中有以下標籤：
        | id      | name       | slug       | count |
        | TAG-001 | Technology | technology | 5     |
      When 系統對標籤集合套用查詢篩選，search "Nonexistent"
      Then 操作成功
      And 查詢結果應為空陣列
