Feature: BuildPaginatedMenuList

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      When 系統對導覽選單集合執行分頁，page 1，per_page 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設為 10

    Example: 未指定 per_page 時預設為 10
      Given 系統中有 15 個導覽選單
      When 系統對導覽選單集合執行分頁，page 1
      Then 操作成功
      And 分頁結果應包含 10 個導覽選單

  Rule: 後置（狀態）- page 預設為 1

    Example: 未指定 page 時預設為 1
      Given 系統中有 15 個導覽選單
      When 系統對導覽選單集合執行分頁
      Then 操作成功
      And 分頁結果的 page 應為 1

  Rule: 後置（狀態）- orderby 預設為 name 且 order 預設為 asc

    Example: 未指定排序時預設為 name asc
      Given 系統中有以下導覽選單：
        | menuId   | name   |
        | MENU-001 | 次選單 |
        | MENU-002 | 主選單 |
      When 系統對導覽選單集合執行分頁
      Then 操作成功
      And 分頁結果的 orderby 應為 "name"
      And 分頁結果的 order 應為 "asc"

  Rule: 後置（狀態）- orderby 為 include 時結果應依 include 陣列中的 ID 順序排列

    Example: orderby include 時依 include 順序排列
      Given 系統中有以下導覽選單：
        | menuId   | name   |
        | MENU-001 | 主選單 |
        | MENU-002 | 次選單 |
        | MENU-003 | 頁尾   |
      When 系統對導覽選單集合執行分頁，orderby "include"，include ["MENU-003", "MENU-001", "MENU-002"]
      Then 操作成功
      And 分頁結果第一個導覽選單應為 "MENU-003"

  Rule: 後置（狀態）- 若無導覽選單應回傳空陣列

    Example: 無導覽選單時回傳空陣列
      When 系統對導覽選單集合執行分頁
      Then 操作成功
      And 查詢結果應為空陣列

  Rule: 後置（狀態）- 回應應包含符合條件的導覽選單總筆數

    Example: 分頁結果包含 total
      Given 系統中有 25 個導覽選單
      When 系統對導覽選單集合執行分頁，page 1，per_page 10
      Then 操作成功
      And 分頁結果的 total 應為 25

  Rule: 後置（狀態）- 回應應包含總頁數

    Example: 分頁結果包含 totalPages
      Given 系統中有 25 個導覽選單
      When 系統對導覽選單集合執行分頁，page 1，per_page 10
      Then 操作成功
      And 分頁結果的 totalPages 應為 3
