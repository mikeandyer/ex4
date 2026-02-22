Feature: BuildPaginatedRevisionResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有 5 筆修訂版本
      When 系統組裝分頁修訂版本回應，revisionIds "REV-1,REV-2,REV-3,REV-4,REV-5"，per_page 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統組裝分頁修訂版本回應，revisionIds <revisionIds>，page <page>，per_page <per_page>
      Then 操作失敗

      Examples:
        | 缺少參數    | revisionIds | page | per_page |
        | revisionIds |             | 1    | 10       |

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設為 10 且 page 預設為 1

    Example: 使用預設分頁參數
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有 15 筆修訂版本
      When 系統組裝分頁修訂版本回應，revisionIds 為 15 筆修訂版本 ID
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本
      And 查詢結果 total 應為 15
      And 查詢結果 total_pages 應為 2

  Rule: 後置（狀態）- orderby 預設為 date 且 order 預設為 desc

    Example: 預設依建立日期降冪排序
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | date                     |
        | REV-1 | 2025-01-01T10:00:00.000Z |
        | REV-2 | 2025-01-02T10:00:00.000Z |
        | REV-3 | 2025-01-03T10:00:00.000Z |
      When 系統組裝分頁修訂版本回應，revisionIds "REV-1,REV-2,REV-3"，page 1，per_page 10
      Then 操作成功
      And 查詢結果第 1 筆的 id 應為 "REV-3"
      And 查詢結果第 2 筆的 id 應為 "REV-2"
      And 查詢結果第 3 筆的 id 應為 "REV-1"

  Rule: 後置（狀態）- 指定 offset 時應跳過前 N 筆

    Example: offset 跳過前 2 筆
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有 5 筆修訂版本
      When 系統組裝分頁修訂版本回應，revisionIds 為 5 筆修訂版本 ID，offset 2，per_page 10
      Then 操作成功
      And 查詢結果應包含 3 筆修訂版本

  Rule: 後置（狀態）- orderby 為 id 時依修訂版本 ID 排序

    Example: 依修訂版本 ID 升冪排序
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    |
        | REV-3 |
        | REV-1 |
        | REV-2 |
      When 系統組裝分頁修訂版本回應，revisionIds "REV-3,REV-1,REV-2"，orderby "id"，order "asc"
      Then 操作成功
      And 查詢結果第 1 筆的 id 應為 "REV-1"
      And 查詢結果第 2 筆的 id 應為 "REV-2"
      And 查詢結果第 3 筆的 id 應為 "REV-3"

  Rule: 後置（狀態）- orderby 為 include 時依 include 陣列中的 ID 順序排列

    Example: 依 include 陣列順序排列
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    |
        | REV-1 |
        | REV-2 |
        | REV-3 |
      When 系統組裝分頁修訂版本回應，revisionIds "REV-3,REV-1,REV-2"，orderby "include"
      Then 操作成功
      And 查詢結果第 1 筆的 id 應為 "REV-3"
      And 查詢結果第 2 筆的 id 應為 "REV-1"
      And 查詢結果第 3 筆的 id 應為 "REV-2"

  Rule: 後置（狀態）- 回應包含 total 與 total_pages

    Example: 正確計算 total 與 total_pages
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有 25 筆修訂版本
      When 系統組裝分頁修訂版本回應，revisionIds 為 25 筆修訂版本 ID，page 1，per_page 10
      Then 操作成功
      And 查詢結果 total 應為 25
      And 查詢結果 total_pages 應為 3

  Rule: 後置（狀態）- view context 不含 raw 欄位

    Example: view context 回傳 rendered 欄位
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title        | content               |
        | REV-1 | My Block Rev | <!-- wp:paragraph --> |
      When 系統組裝分頁修訂版本回應，revisionIds "REV-1"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "id"
      And 查詢結果第 1 筆應包含欄位 "author"
      And 查詢結果第 1 筆應包含欄位 "date"
      And 查詢結果第 1 筆應包含欄位 "parent"
      And 查詢結果第 1 筆應包含欄位 "slug"
      And 查詢結果第 1 筆的 title 應包含 "rendered"
      And 查詢結果第 1 筆的 title 不應包含 "raw"
      And 查詢結果第 1 筆的 content 應包含 "rendered"
      And 查詢結果第 1 筆的 content 不應包含 "raw"

  Rule: 後置（狀態）- edit context 包含 raw 與 rendered 欄位

    Example: edit context 回傳完整欄位
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title        | content               |
        | REV-1 | My Block Rev | <!-- wp:paragraph --> |
      When 系統組裝分頁修訂版本回應，revisionIds "REV-1"，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆的 title 應包含 "raw"
      And 查詢結果第 1 筆的 title 應包含 "rendered"
      And 查詢結果第 1 筆的 content 應包含 "raw"
      And 查詢結果第 1 筆的 content 應包含 "rendered"

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title        |
        | REV-1 | My Block Rev |
      When 系統組裝分頁修訂版本回應，revisionIds "REV-1"，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含欄位 "id"
      And 查詢結果第 1 筆應包含欄位 "author"
      And 查詢結果第 1 筆應包含欄位 "date"
      And 查詢結果第 1 筆應包含欄位 "parent"
      And 查詢結果第 1 筆應包含欄位 "slug"
      And 查詢結果第 1 筆不應包含欄位 "content"
      And 查詢結果第 1 筆不應包含欄位 "date_gmt"
      And 查詢結果第 1 筆不應包含欄位 "modified_gmt"
      And 查詢結果第 1 筆不應包含欄位 "guid"

  Rule: 後置（狀態）- 區塊修訂版本不包含 excerpt 欄位

    Example: 任何 context 皆不回傳 excerpt
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title        |
        | REV-1 | My Block Rev |
      When 系統組裝分頁修訂版本回應，revisionIds "REV-1"，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆不應包含欄位 "excerpt"
