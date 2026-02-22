Feature: BuildPaginatedPageResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有 5 筆頁面
      When 系統對頁面集合進行排序分頁，per_page 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  Rule: 前置（參數）- orderby 為 relevance 時必須同時提供 search 參數

    Example: orderby relevance 未提供 search 時操作失敗
      Given 系統中有 5 筆頁面
      When 系統對頁面集合進行排序分頁，orderby "relevance"
      Then 操作失敗
      And 錯誤訊息應為 "orderby relevance requires search parameter"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- per_page 預設為 10

    Example: 未指定 per_page 時預設取 10 筆
      Given 系統中有 15 筆頁面
      When 系統對頁面集合進行排序分頁
      Then 操作成功
      And 查詢結果應包含 10 筆頁面

  Rule: 後置（狀態）- page 預設為 1

    Example: 未指定 page 時預設取第 1 頁
      Given 系統中有 15 筆頁面
      When 系統對頁面集合進行排序分頁
      Then 操作成功
      And 查詢結果應為第 1 頁的頁面

  Rule: 後置（狀態）- orderby 預設為 date，order 預設為 desc

    Example: 預設依日期降序排列
      Given 系統中有以下頁面：
        | key      | title  | 作者  | status  | date                |
        | PAGE-001 | Old    | Alice | publish | 2025-01-01T10:00:00 |
        | PAGE-002 | New    | Alice | publish | 2025-06-01T10:00:00 |
      When 系統對頁面集合進行排序分頁
      Then 操作成功
      And 查詢結果的第 1 筆應為 "PAGE-002"

  Rule: 後置（狀態）- 指定 offset 時跳過前 N 筆

    Example: offset 為 5 時跳過前 5 筆
      Given 系統中有 15 筆頁面
      When 系統對頁面集合進行排序分頁，per_page 5，offset 5
      Then 操作成功
      And 查詢結果應包含 5 筆頁面
      And 查詢結果應從第 6 筆開始

  Rule: 後置（狀態）- orderby 為 include 時結果依 include 陣列順序排列

    Example: 依 include 順序排列
      Given 系統中有以下頁面：
        | key      | title  | 作者  | status  |
        | PAGE-001 | Alpha  | Alice | publish |
        | PAGE-002 | Bravo  | Alice | publish |
        | PAGE-003 | Charlie| Alice | publish |
      When 系統對頁面集合進行排序分頁，orderby "include"，include "PAGE-003,PAGE-001,PAGE-002"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "PAGE-003"
      And 查詢結果的第 2 筆應為 "PAGE-001"
      And 查詢結果的第 3 筆應為 "PAGE-002"

  Rule: 後置（狀態）- orderby 為 title 時依標題排序

    Example: 依標題升序排列
      Given 系統中有以下頁面：
        | key      | title   | 作者  | status  |
        | PAGE-001 | Bravo   | Alice | publish |
        | PAGE-002 | Alpha   | Alice | publish |
      When 系統對頁面集合進行排序分頁，orderby "title"，order "asc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "PAGE-002"

  Rule: 後置（狀態）- orderby 為 menu_order 時依選單排序值排序

    Example: 依選單排序值升序排列
      Given 系統中有以下頁面：
        | key      | title   | menu_order | 作者  | status  |
        | PAGE-001 | About   | 3          | Alice | publish |
        | PAGE-002 | Home    | 1          | Alice | publish |
        | PAGE-003 | Contact | 2          | Alice | publish |
      When 系統對頁面集合進行排序分頁，orderby "menu_order"，order "asc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "PAGE-002"
      And 查詢結果的第 2 筆應為 "PAGE-003"
      And 查詢結果的第 3 筆應為 "PAGE-001"

  Rule: 後置（狀態）- orderby 為 parent 時依父頁面 ID 排序

    Example: 依父頁面 ID 升序排列
      Given 系統中有以下頁面：
        | key      | title   | parent   | 作者  | status  |
        | PAGE-001 | Child B | PAGE-003 | Alice | publish |
        | PAGE-002 | Root    | 0        | Alice | publish |
      When 系統對頁面集合進行排序分頁，orderby "parent"，order "asc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "PAGE-002"

  Rule: 後置（狀態）- 回應應包含總筆數與總頁數

    Example: 總筆數與總頁數正確計算
      Given 系統中有 25 筆頁面
      When 系統對頁面集合進行排序分頁，per_page 10
      Then 操作成功
      And 查詢結果的總筆數應為 25
      And 查詢結果的總頁數應為 3

  Rule: 後置（狀態）- view context 回傳 rendered 欄位不含 raw

    Example: view context 不含 raw 與 password
      Given 系統中有以下頁面：
        | key      | title    | 作者  | status  |
        | PAGE-001 | About Us | Alice | publish |
      When 系統對頁面集合進行排序分頁，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含 title rendered
      And 查詢結果第 1 筆不應包含 title raw
      And 查詢結果第 1 筆不應包含 password

  Rule: 後置（狀態）- edit context 回傳所有欄位含 raw

    Example: edit context 包含 raw 與 password
      Given 系統中有以下頁面：
        | key      | title    | 作者  | status  |
        | PAGE-001 | About Us | Alice | publish |
      When 系統對頁面集合進行排序分頁，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆應包含 title raw
      And 查詢結果第 1 筆應包含 password
      And 查詢結果第 1 筆應包含 generated_slug
      And 查詢結果第 1 筆應包含 permalink_template

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 精簡欄位
      Given 系統中有以下頁面：
        | key      | title    | 作者  | status  |
        | PAGE-001 | About Us | Alice | publish |
      When 系統對頁面集合進行排序分頁，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含 id
      And 查詢結果第 1 筆應包含 date
      And 查詢結果第 1 筆應包含 slug
      And 查詢結果第 1 筆應包含 type
      And 查詢結果第 1 筆應包含 link
      And 查詢結果第 1 筆應包含 title rendered
      And 查詢結果第 1 筆應包含 excerpt rendered
      And 查詢結果第 1 筆應包含 author
      And 查詢結果第 1 筆應包含 featured_media
      And 查詢結果第 1 筆不應包含 content
