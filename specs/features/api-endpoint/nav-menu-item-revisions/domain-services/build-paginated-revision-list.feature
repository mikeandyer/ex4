Feature: BuildPaginatedRevisionList

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 預設參數時正常執行
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統對選單項目 "MENUITEM-001" 的修訂版本執行分頁
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 預設依日期降序排列

    Example: 最新的修訂版本在前
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有以下修訂版本：
        | revisionId | date                |
        | REV-001    | 2024-01-01T10:00:00 |
        | REV-002    | 2024-01-02T10:00:00 |
      When 系統對選單項目 "MENUITEM-001" 的修訂版本執行分頁
      Then 操作成功
      And 分頁結果第一筆修訂版本應為 "REV-002"

  Rule: 後置（狀態）- per_page 預設為 10

    Example: 未指定 per_page 時預設為 10
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有 15 筆修訂版本
      When 系統對選單項目 "MENUITEM-001" 的修訂版本執行分頁
      Then 操作成功
      And 分頁結果應包含 10 筆修訂版本

  Rule: 後置（狀態）- page 預設為 1

    Example: 未指定 page 時預設為 1
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有 15 筆修訂版本
      When 系統對選單項目 "MENUITEM-001" 的修訂版本執行分頁
      Then 操作成功
      And 分頁結果的 page 應為 1

  Rule: 後置（狀態）- 若選單項目無修訂版本應回傳空陣列

    Example: 無修訂版本時回傳空陣列
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 無任何修訂版本
      When 系統對選單項目 "MENUITEM-001" 的修訂版本執行分頁
      Then 操作成功
      And 查詢結果應為空陣列

  Rule: 後置（狀態）- 回應應包含符合條件的修訂版本總筆數

    Example: 分頁結果包含 total
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有 25 筆修訂版本
      When 系統對選單項目 "MENUITEM-001" 的修訂版本執行分頁，page 1，per_page 10
      Then 操作成功
      And 分頁結果的 total 應為 25

  Rule: 後置（狀態）- 回應應包含總頁數

    Example: 分頁結果包含 totalPages
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有 25 筆修訂版本
      When 系統對選單項目 "MENUITEM-001" 的修訂版本執行分頁，page 1，per_page 10
      Then 操作成功
      And 分頁結果的 totalPages 應為 3
