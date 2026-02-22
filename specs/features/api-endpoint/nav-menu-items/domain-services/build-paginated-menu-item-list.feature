Feature: BuildPaginatedMenuItemList

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      When 系統對選單項目集合執行分頁，page 1，per_page 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設為 100

    Example: 未指定 per_page 時預設為 100
      Given 系統中有 120 個選單項目
      When 系統對選單項目集合執行分頁，page 1
      Then 操作成功
      And 分頁結果應包含 100 個選單項目

  Rule: 後置（狀態）- page 預設為 1

    Example: 未指定 page 時預設為 1
      Given 系統中有 50 個選單項目
      When 系統對選單項目集合執行分頁
      Then 操作成功
      And 分頁結果的 page 應為 1

  Rule: 後置（狀態）- orderby 預設為 menu_order 且 order 預設為 asc

    Example: 未指定排序時預設為 menu_order asc
      Given 系統中有以下選單項目：
        | itemId       | title | menu_order |
        | MENUITEM-001 | 首頁  | 2          |
        | MENUITEM-002 | 關於  | 1          |
      When 系統對選單項目集合執行分頁
      Then 操作成功
      And 分頁結果的 orderby 應為 "menu_order"
      And 分頁結果的 order 應為 "asc"
      And 分頁結果第一個選單項目應為 "MENUITEM-002"

  Rule: 後置（狀態）- 若無選單項目應回傳空陣列

    Example: 無選單項目時回傳空陣列
      When 系統對選單項目集合執行分頁
      Then 操作成功
      And 查詢結果應為空陣列

  Rule: 後置（狀態）- 回應應包含符合條件的選單項目總筆數

    Example: 分頁結果包含 total
      Given 系統中有 50 個選單項目
      When 系統對選單項目集合執行分頁，page 1，per_page 10
      Then 操作成功
      And 分頁結果的 total 應為 50

  Rule: 後置（狀態）- 回應應包含總頁數

    Example: 分頁結果包含 totalPages
      Given 系統中有 50 個選單項目
      When 系統對選單項目集合執行分頁，page 1，per_page 10
      Then 操作成功
      And 分頁結果的 totalPages 應為 5
