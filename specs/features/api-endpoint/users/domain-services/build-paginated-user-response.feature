Feature: BuildPaginatedUserResponse

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
    And 系統中有以下用戶 ID 集合：
      | key     | name        | slug     | email              | registered_date       |
      | USR-001 | Alpha User  | alpha    | alpha@example.com  | 2025-01-01T00:00:00   |
      | USR-002 | Beta User   | beta     | beta@example.com   | 2025-02-01T00:00:00   |
      | USR-003 | Gamma User  | gamma    | gamma@example.com  | 2025-03-01T00:00:00   |
      | USR-004 | Delta User  | delta    | delta@example.com  | 2025-04-01T00:00:00   |
      | USR-005 | Epsilon User| epsilon  | epsilon@example.com| 2025-05-01T00:00:00   |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      When 系統對用戶集合執行分頁組裝，per_page 101，page 1，orderby "name"，order "asc"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- per_page 預設應為 10 且 page 預設應為 1

    Example: 不指定分頁參數時使用預設值
      When 系統對用戶集合執行分頁組裝，context "view"
      Then 操作成功
      And 查詢結果應包含 5 筆用戶
      And 查詢結果的總筆數應為 5
      And 查詢結果的總頁數應為 1

  Rule: 後置（狀態）- 依 per_page 與 page 正確分頁

    Example: 第一頁取 2 筆
      When 系統對用戶集合執行分頁組裝，per_page 2，page 1，orderby "name"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果應包含 2 筆用戶
      And 查詢結果的總筆數應為 5
      And 查詢結果的總頁數應為 3

    Example: 第二頁取 2 筆
      When 系統對用戶集合執行分頁組裝，per_page 2，page 2，orderby "name"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果應包含 2 筆用戶

  Rule: 後置（狀態）- 指定 offset 時應跳過前 N 筆

    Example: offset 2 跳過前兩筆
      When 系統對用戶集合執行分頁組裝，per_page 2，page 1，offset 2，orderby "name"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果應包含 2 筆用戶

  Rule: 後置（狀態）- orderby 為 name 時應依顯示名稱排序

    Example: 依名稱升序排列
      When 系統對用戶集合執行分頁組裝，per_page 5，page 1，orderby "name"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為用戶 "USR-001"
      And 查詢結果第 5 筆應為用戶 "USR-005"

  Rule: 後置（狀態）- orderby 為 id 時應依用戶 ID 排序

    Example: 依 ID 降序排列
      When 系統對用戶集合執行分頁組裝，per_page 5，page 1，orderby "id"，order "desc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為用戶 "USR-005"

  Rule: 後置（狀態）- orderby 為 registered_date 時應依註冊日期排序

    Example: 依註冊日期升序排列
      When 系統對用戶集合執行分頁組裝，per_page 5，page 1，orderby "registered_date"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應為用戶 "USR-001"
      And 查詢結果第 5 筆應為用戶 "USR-005"

  Rule: 後置（狀態）- orderby 為 include 時結果應依 include 陣列中的 ID 順序排列

    Example: 依 include 順序排列
      When 系統對用戶集合執行分頁組裝，per_page 5，page 1，orderby "include"，order "asc"，context "view"，include ["USR-003", "USR-001", "USR-005"]
      Then 操作成功
      And 查詢結果第 1 筆應為用戶 "USR-003"
      And 查詢結果第 2 筆應為用戶 "USR-001"
      And 查詢結果第 3 筆應為用戶 "USR-005"

  Rule: 後置（狀態）- view context 每位用戶應回傳公開欄位

    Example: view context 不含 email 與 roles
      When 系統對用戶集合執行分頁組裝，per_page 5，page 1，orderby "name"，order "asc"，context "view"
      Then 操作成功
      And 查詢結果中每位用戶應包含欄位 "id"
      And 查詢結果中每位用戶應包含欄位 "name"
      And 查詢結果中每位用戶不應包含欄位 "email"
      And 查詢結果中每位用戶不應包含欄位 "roles"
      And 查詢結果中每位用戶不應包含欄位 "username"

  Rule: 後置（狀態）- edit context 每位用戶應回傳所有欄位

    Example: edit context 含 email 與 roles
      When 系統對用戶集合執行分頁組裝，per_page 5，page 1，orderby "name"，order "asc"，context "edit"
      Then 操作成功
      And 查詢結果中每位用戶應包含欄位 "email"
      And 查詢結果中每位用戶應包含欄位 "roles"
      And 查詢結果中每位用戶應包含欄位 "username"
      And 查詢結果中每位用戶應包含欄位 "registered_date"
      And 查詢結果中每位用戶應包含欄位 "capabilities"

  Rule: 後置（狀態）- embed context 每位用戶應回傳精簡欄位

    Example: embed context 僅含精簡欄位
      When 系統對用戶集合執行分頁組裝，per_page 5，page 1，orderby "name"，order "asc"，context "embed"
      Then 操作成功
      And 查詢結果中每位用戶應包含欄位 "id"
      And 查詢結果中每位用戶應包含欄位 "name"
      And 查詢結果中每位用戶應包含欄位 "url"
      And 查詢結果中每位用戶應包含欄位 "link"
      And 查詢結果中每位用戶應包含欄位 "slug"
      And 查詢結果中每位用戶應包含欄位 "avatar_urls"
      And 查詢結果中每位用戶不應包含欄位 "description"
      And 查詢結果中每位用戶不應包含欄位 "email"
