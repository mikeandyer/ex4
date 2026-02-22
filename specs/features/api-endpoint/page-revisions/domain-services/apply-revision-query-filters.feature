Feature: ApplyRevisionQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 查詢參數皆為選填

    Example: 未提供任何篩選條件時使用預設排序
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     | date                |
        | REV-001 | 2025-01-01T10:00:00 |
        | REV-002 | 2025-01-02T10:00:00 |
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-002"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 預設依日期降序排列

    Example: 最新的修訂版本在前
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     | date                |
        | REV-001 | 2025-01-01T10:00:00 |
        | REV-002 | 2025-01-02T10:00:00 |
        | REV-003 | 2025-01-03T10:00:00 |
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-003"
      And 查詢結果的第 2 筆應為 "REV-002"
      And 查詢結果的第 3 筆應為 "REV-001"

  Rule: 後置（狀態）- 指定 orderby 為 date 時依建立日期排序

    Example: 依日期升序排列
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     | date                |
        | REV-001 | 2025-01-01T10:00:00 |
        | REV-002 | 2025-01-03T10:00:00 |
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件，orderby "date"，order "asc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-001"
      And 查詢結果的第 2 筆應為 "REV-002"

  Rule: 後置（狀態）- 指定 orderby 為 id 時依修訂版本 ID 排序

    Example: 依 ID 降序排列
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     |
        | REV-001 |
        | REV-002 |
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件，orderby "id"，order "desc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-002"
      And 查詢結果的第 2 筆應為 "REV-001"

  Rule: 後置（狀態）- 指定 orderby 為 slug 時依 slug 排序

    Example: 依 slug 升序排列
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     | slug        |
        | REV-001 | rev-beta    |
        | REV-002 | rev-alpha   |
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件，orderby "slug"，order "asc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-002"
      And 查詢結果的第 2 筆應為 "REV-001"

  Rule: 後置（狀態）- 指定 search 時對標題與內容進行搜尋

    Example: 搜尋標題包含關鍵字的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     | title         |
        | REV-001 | About Us      |
        | REV-002 | Contact Page  |
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件，search "Contact"
      Then 操作成功
      And 查詢結果應包含 1 筆修訂版本
      And 查詢結果的第 1 筆應為 "REV-002"

  Rule: 後置（狀態）- 指定 include 時結果僅包含指定 ID 的修訂版本

    Example: 僅包含指定 ID 的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     |
        | REV-001 |
        | REV-002 |
        | REV-003 |
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件，include "REV-001,REV-003"
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本

  Rule: 後置（狀態）- 指定 exclude 時結果排除指定 ID 的修訂版本

    Example: 排除指定 ID 的修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     |
        | REV-001 |
        | REV-002 |
        | REV-003 |
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件，exclude "REV-002"
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本

  Rule: 後置（狀態）- 無修訂版本時回傳空列表

    Example: 頁面無修訂版本
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 無修訂版本
      When 系統對頁面 "PAGE-001" 的修訂版本套用查詢條件
      Then 操作成功
      And 查詢結果應為空列表
