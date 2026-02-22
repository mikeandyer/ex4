Feature: ApplyNavigationQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 查詢參數皆為選填

    Example: 未提供任何篩選條件時回傳所有可見導航
      Given 系統中有以下導航：
        | key     | title     | status  | date                |
        | NAV-001 | Menu A    | publish | 2025-01-01T10:00:00 |
        | NAV-002 | Menu B    | publish | 2025-01-02T10:00:00 |
      When 系統對導航集合套用查詢條件
      Then 操作成功
      And 查詢結果應包含 2 筆導航

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 預設依日期降序排列

    Example: 最新的導航在前
      Given 系統中有以下導航：
        | key     | title  | status  | date                |
        | NAV-001 | Menu A | publish | 2025-01-01T10:00:00 |
        | NAV-002 | Menu B | publish | 2025-01-03T10:00:00 |
      When 系統對導航集合套用查詢條件
      Then 操作成功
      And 查詢結果的第 1 筆應為 "NAV-002"

  Rule: 後置（狀態）- 指定 search 時對標題與內容進行搜尋

    Example: 搜尋標題包含關鍵字的導航
      Given 系統中有以下導航：
        | key     | title       | status  |
        | NAV-001 | Main Menu   | publish |
        | NAV-002 | Footer Nav  | publish |
      When 系統對導航集合套用查詢條件，search "Footer"
      Then 操作成功
      And 查詢結果應包含 1 筆導航
      And 查詢結果的第 1 筆應為 "NAV-002"

  Rule: 後置（狀態）- 搜尋無結果時回傳空陣列

    Example: 無匹配的搜尋結果
      Given 系統中有以下導航：
        | key     | title     | status  |
        | NAV-001 | Main Menu | publish |
      When 系統對導航集合套用查詢條件，search "Nonexistent"
      Then 操作成功
      And 查詢結果應為空列表

  Rule: 後置（狀態）- 指定 orderby 為 title 時依標題排序

    Example: 依標題升序排列
      Given 系統中有以下導航：
        | key     | title  | status  |
        | NAV-001 | Bravo  | publish |
        | NAV-002 | Alpha  | publish |
      When 系統對導航集合套用查詢條件，orderby "title"，order "asc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "NAV-002"
      And 查詢結果的第 2 筆應為 "NAV-001"

  Rule: 後置（狀態）- 指定 orderby 為 id 時依導航 ID 排序

    Example: 依 ID 降序排列
      Given 系統中有以下導航：
        | key     | title  | status  |
        | NAV-001 | Menu A | publish |
        | NAV-002 | Menu B | publish |
      When 系統對導航集合套用查詢條件，orderby "id"，order "desc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "NAV-002"

  Rule: 後置（狀態）- 指定 orderby 為 slug 時依 slug 排序

    Example: 依 slug 升序排列
      Given 系統中有以下導航：
        | key     | title  | slug     | status  |
        | NAV-001 | Menu B | menu-b   | publish |
        | NAV-002 | Menu A | menu-a   | publish |
      When 系統對導航集合套用查詢條件，orderby "slug"，order "asc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "NAV-002"

  Rule: 後置（狀態）- 指定 orderby 為 modified 時依修改日期排序

    Example: 依修改日期降序排列
      Given 系統中有以下導航：
        | key     | title  | status  | modified            |
        | NAV-001 | Menu A | publish | 2025-01-01T10:00:00 |
        | NAV-002 | Menu B | publish | 2025-01-05T10:00:00 |
      When 系統對導航集合套用查詢條件，orderby "modified"，order "desc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "NAV-002"
