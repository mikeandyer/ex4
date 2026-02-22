Feature: ApplyPageQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 查詢參數皆為選填

    Example: 未提供任何篩選條件時回傳所有可見頁面
      Given 系統中有以下頁面：
        | key      | title    | 作者  | status  |
        | PAGE-001 | About    | Alice | publish |
        | PAGE-002 | Contact  | Alice | publish |
      When 系統對頁面集合套用查詢條件
      Then 操作成功
      And 查詢結果應包含 2 筆頁面

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 指定 author 時結果僅包含該作者的頁面

    Example: 篩選特定作者的頁面
      Given 系統中有以下頁面：
        | key      | title    | 作者  | status  |
        | PAGE-001 | About    | Alice | publish |
        | PAGE-002 | Contact  | Bob   | publish |
      When 系統對頁面集合套用查詢條件，author "Alice"
      Then 操作成功
      And 查詢結果應包含 1 筆頁面
      And 查詢結果的第 1 筆應為 "PAGE-001"

  Rule: 後置（狀態）- 指定 author_exclude 時結果排除該作者的頁面

    Example: 排除特定作者的頁面
      Given 系統中有以下頁面：
        | key      | title    | 作者  | status  |
        | PAGE-001 | About    | Alice | publish |
        | PAGE-002 | Contact  | Bob   | publish |
      When 系統對頁面集合套用查詢條件，author_exclude "Alice"
      Then 操作成功
      And 查詢結果應包含 1 筆頁面
      And 查詢結果的第 1 筆應為 "PAGE-002"

  Rule: 後置（狀態）- 指定 after 時結果僅包含發布日期在該時間之後的頁面

    Example: 篩選指定日期之後的頁面
      Given 系統中有以下頁面：
        | key      | title  | 作者  | status  | date                |
        | PAGE-001 | Old    | Alice | publish | 2025-01-01T10:00:00 |
        | PAGE-002 | New    | Alice | publish | 2025-06-01T10:00:00 |
      When 系統對頁面集合套用查詢條件，after "2025-03-01T00:00:00"
      Then 操作成功
      And 查詢結果應包含 1 筆頁面
      And 查詢結果的第 1 筆應為 "PAGE-002"

  Rule: 後置（狀態）- 指定 search 時對 title、content、excerpt 進行全文搜尋

    Example: 搜尋標題包含關鍵字的頁面
      Given 系統中有以下頁面：
        | key      | title      | 作者  | status  |
        | PAGE-001 | About Us   | Alice | publish |
        | PAGE-002 | Contact    | Alice | publish |
      When 系統對頁面集合套用查詢條件，search "About"
      Then 操作成功
      And 查詢結果應包含 1 筆頁面
      And 查詢結果的第 1 筆應為 "PAGE-001"

  Rule: 後置（狀態）- 指定 search_columns 時僅搜尋指定的欄位

    Example: 僅搜尋 title 欄位
      Given 系統中有以下頁面：
        | key      | title    | content          | 作者  | status  |
        | PAGE-001 | About    | Contact info     | Alice | publish |
        | PAGE-002 | Services | About our work   | Alice | publish |
      When 系統對頁面集合套用查詢條件，search "About"，search_columns "title"
      Then 操作成功
      And 查詢結果應包含 1 筆頁面
      And 查詢結果的第 1 筆應為 "PAGE-001"

  Rule: 後置（狀態）- 指定 include 時結果僅包含指定 ID 的頁面

    Example: 僅包含指定 ID 的頁面
      Given 系統中有以下頁面：
        | key      | title    | 作者  | status  |
        | PAGE-001 | About    | Alice | publish |
        | PAGE-002 | Contact  | Alice | publish |
        | PAGE-003 | Services | Alice | publish |
      When 系統對頁面集合套用查詢條件，include "PAGE-001,PAGE-003"
      Then 操作成功
      And 查詢結果應包含 2 筆頁面

  Rule: 後置（狀態）- 指定 slug 時結果僅包含指定 slug 的頁面

    Example: 篩選特定 slug 的頁面
      Given 系統中有以下頁面：
        | key      | title    | slug     | 作者  | status  |
        | PAGE-001 | About    | about    | Alice | publish |
        | PAGE-002 | Contact  | contact  | Alice | publish |
      When 系統對頁面集合套用查詢條件，slug "contact"
      Then 操作成功
      And 查詢結果應包含 1 筆頁面
      And 查詢結果的第 1 筆應為 "PAGE-002"

  Rule: 後置（狀態）- 指定 parent 時結果僅包含該父頁面的直接子頁面

    Example: 篩選頂層頁面
      Given 系統中有以下頁面：
        | key      | title    | parent   | 作者  | status  |
        | PAGE-001 | Parent   | 0        | Alice | publish |
        | PAGE-002 | Child    | PAGE-001 | Alice | publish |
      When 系統對頁面集合套用查詢條件，parent 0
      Then 操作成功
      And 查詢結果應包含 1 筆頁面
      And 查詢結果的第 1 筆應為 "PAGE-001"

  Rule: 後置（狀態）- 指定 parent_exclude 時結果排除該父頁面的直接子頁面

    Example: 排除特定父頁面的子頁面
      Given 系統中有以下頁面：
        | key      | title    | parent   | 作者  | status  |
        | PAGE-001 | Parent   | 0        | Alice | publish |
        | PAGE-002 | Child A  | PAGE-001 | Alice | publish |
        | PAGE-003 | Child B  | 0        | Alice | publish |
      When 系統對頁面集合套用查詢條件，parent_exclude "PAGE-001"
      Then 操作成功
      And 查詢結果應包含 2 筆頁面
