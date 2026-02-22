Feature: ApplyCategoryQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 篩選參數為選填

    Example: 未提供任何篩選參數時回傳所有分類
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
        | CAT-002 | Science    | 0      | 3     |
      When 系統對分類集合套用查詢條件
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果應包含 "CAT-002"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 search 時對分類名稱進行搜尋

    Example: 搜尋分類名稱
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
        | CAT-002 | Science    | 0      | 3     |
      When 系統對分類集合套用查詢條件，search "Tech"
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果不應包含 "CAT-002"

  Rule: 後置（狀態）- 搜尋無結果時回傳空陣列

    Example: 搜尋無匹配結果
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
      When 系統對分類集合套用查詢條件，search "Nonexistent"
      Then 操作成功
      And 查詢結果應為空陣列

  Rule: 後置（狀態）- 指定 parent 為 0 時僅回傳頂層分類

    Example: 篩選頂層分類
      Given 系統中有以下分類：
        | id      | name       | parent  | count |
        | CAT-001 | Technology | 0       | 5     |
        | CAT-002 | Frontend   | CAT-001 | 2     |
      When 系統對分類集合套用查詢條件，parent 0
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果不應包含 "CAT-002"

  Rule: 後置（狀態）- 指定 parent 為特定 ID 時僅回傳該父分類的直接子分類

    Example: 篩選特定父分類的子分類
      Given 系統中有以下分類：
        | id      | name       | parent  | count |
        | CAT-001 | Technology | 0       | 5     |
        | CAT-002 | Frontend   | CAT-001 | 2     |
        | CAT-003 | Backend    | CAT-001 | 3     |
      When 系統對分類集合套用查詢條件，parent "CAT-001"
      Then 操作成功
      And 查詢結果應包含 "CAT-002"
      And 查詢結果應包含 "CAT-003"
      And 查詢結果不應包含 "CAT-001"

  Rule: 後置（狀態）- hide_empty 為 true 時僅回傳 count 大於 0 的分類

    Example: 隱藏空分類
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
        | CAT-002 | Empty Cat  | 0      | 0     |
      When 系統對分類集合套用查詢條件，hide_empty true
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果不應包含 "CAT-002"

  Rule: 後置（狀態）- hide_empty 為 false 時回傳所有分類含空分類

    Example: 顯示所有分類含空分類
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
        | CAT-002 | Empty Cat  | 0      | 0     |
      When 系統對分類集合套用查詢條件，hide_empty false
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果應包含 "CAT-002"

  Rule: 後置（狀態）- 指定 include 時結果僅包含指定 ID 的分類

    Example: 篩選指定 ID 的分類
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
        | CAT-002 | Science    | 0      | 3     |
        | CAT-003 | Art        | 0      | 1     |
      When 系統對分類集合套用查詢條件，include ["CAT-001", "CAT-003"]
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果應包含 "CAT-003"
      And 查詢結果不應包含 "CAT-002"

  Rule: 後置（狀態）- 指定 exclude 時結果排除指定 ID 的分類

    Example: 排除指定 ID 的分類
      Given 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
        | CAT-002 | Science    | 0      | 3     |
      When 系統對分類集合套用查詢條件，exclude ["CAT-002"]
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果不應包含 "CAT-002"

  Rule: 後置（狀態）- 指定 slug 時結果僅包含指定 slug 的分類

    Example: 篩選指定 slug 的分類
      Given 系統中有以下分類：
        | id      | name       | slug       | parent | count |
        | CAT-001 | Technology | technology | 0      | 5     |
        | CAT-002 | Science    | science    | 0      | 3     |
      When 系統對分類集合套用查詢條件，slug "technology"
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果不應包含 "CAT-002"

  Rule: 後置（狀態）- 指定 post 時結果僅包含該文章關聯的分類

    Example: 篩選文章關聯的分類
      Given 系統中有文章 "POST-001"，分類為 "CAT-001"
      And 系統中有以下分類：
        | id      | name       | parent | count |
        | CAT-001 | Technology | 0      | 5     |
        | CAT-002 | Science    | 0      | 3     |
      When 系統對分類集合套用查詢條件，post "POST-001"
      Then 操作成功
      And 查詢結果應包含 "CAT-001"
      And 查詢結果不應包含 "CAT-002"
