Feature: ApplyRevisionQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- orderby 與 order 為選填

    Example: 未提供排序參數時使用預設排序
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有以下修訂版本：
        | key     | date                |
        | REV-001 | 2025-01-01T10:00:00 |
        | REV-002 | 2025-01-02T10:00:00 |
      When 系統對導航 "NAV-001" 的修訂版本套用查詢條件
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-002"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 預設依日期降序排列

    Example: 最新的修訂版本在前
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有以下修訂版本：
        | key     | date                |
        | REV-001 | 2025-01-01T10:00:00 |
        | REV-002 | 2025-01-02T10:00:00 |
        | REV-003 | 2025-01-03T10:00:00 |
      When 系統對導航 "NAV-001" 的修訂版本套用查詢條件
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-003"
      And 查詢結果的第 2 筆應為 "REV-002"
      And 查詢結果的第 3 筆應為 "REV-001"

  Rule: 後置（狀態）- 指定 orderby 為 date 時依建立日期排序

    Example: 依日期升序排列
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有以下修訂版本：
        | key     | date                |
        | REV-001 | 2025-01-01T10:00:00 |
        | REV-002 | 2025-01-03T10:00:00 |
      When 系統對導航 "NAV-001" 的修訂版本套用查詢條件，orderby "date"，order "asc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-001"
      And 查詢結果的第 2 筆應為 "REV-002"

  Rule: 後置（狀態）- 指定 orderby 為 id 時依修訂版本 ID 排序

    Example: 依 ID 降序排列
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有以下修訂版本：
        | key     |
        | REV-001 |
        | REV-002 |
      When 系統對導航 "NAV-001" 的修訂版本套用查詢條件，orderby "id"，order "desc"
      Then 操作成功
      And 查詢結果的第 1 筆應為 "REV-002"
      And 查詢結果的第 2 筆應為 "REV-001"

  Rule: 後置（狀態）- 無修訂版本時回傳空列表

    Example: 導航無修訂版本
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 無修訂版本
      When 系統對導航 "NAV-001" 的修訂版本套用查詢條件
      Then 操作成功
      And 查詢結果應為空列表
