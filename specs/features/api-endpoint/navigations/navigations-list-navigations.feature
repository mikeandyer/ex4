
Feature: 導航列表
  作為用戶
  我想要查詢導航列表
  以便瀏覽網站上的所有導航選單

  # 參考: https://developer.wordpress.org/rest-api/reference/navigations/#list-navigations

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回已發布導航，依日期降序，每頁 10 筆

    Example: 未認證用戶查詢導航列表，僅返回已發布導航
      Given 系統中有以下導航：
        | id      | author | title        | status  | date                |
        | NAV-001 | Alice  | Main Nav     | PUBLISH | 2026-01-01T10:00:00 |
        | NAV-002 | Alice  | Draft Nav    | DRAFT   | 2026-01-02T10:00:00 |
        | NAV-003 | Bob    | Footer Nav   | PUBLISH | 2026-01-03T10:00:00 |
        | NAV-004 | Alice  | Private Nav  | PRIVATE | 2026-01-04T10:00:00 |
      When 未認證用戶查詢導航列表
      Then 操作成功
      And 查詢結果應包含 2 個導航
      And 第 1 個導航的標題應為 "Footer Nav"
      And 第 2 個導航的標題應為 "Main Nav"

    Example: 導航的 type 應為 wp_navigation
      Given 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 未認證用戶查詢導航列表
      Then 操作成功
      And 第 1 個導航的 type 應為 "wp_navigation"

  # ==========================================================
  # 分頁 (page, per_page, offset)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有 15 個已發布導航
      When 未認證用戶查詢導航列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個導航
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有 15 個已發布導航
      When 未認證用戶查詢導航列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 個導航

    Example: 預設每頁 10 筆
      Given 系統中有 15 個已發布導航
      When 未認證用戶查詢導航列表
      Then 操作成功
      And 查詢結果應包含 10 個導航

    Example: 使用 offset 跳過前 N 筆
      Given 系統中有 15 個已發布導航
      When 未認證用戶查詢導航列表，offset 為 5，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 10 個導航

    Example: per_page 最大值為 100
      When 未認證用戶查詢導航列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依標題升序排列
      Given 系統中有以下導航：
        | id      | author | title   | status  |
        | NAV-001 | Alice  | Charlie | PUBLISH |
        | NAV-002 | Alice  | Alpha   | PUBLISH |
        | NAV-003 | Alice  | Bravo   | PUBLISH |
      When 未認證用戶查詢導航列表，排序為 "title" 順序為 "asc"
      Then 操作成功
      And 第 1 個導航的標題應為 "Alpha"
      And 第 2 個導航的標題應為 "Bravo"
      And 第 3 個導航的標題應為 "Charlie"

    Example: 依 ID 升序排列
      Given 系統中有以下導航：
        | id      | author | title  | status  |
        | NAV-003 | Alice  | Third  | PUBLISH |
        | NAV-001 | Alice  | First  | PUBLISH |
        | NAV-002 | Alice  | Second | PUBLISH |
      When 未認證用戶查詢導航列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 個導航的標題應為 "First"
      And 第 2 個導航的標題應為 "Second"
      And 第 3 個導航的標題應為 "Third"

    Example: 依 slug 升序排列
      Given 系統中有以下導航：
        | id      | author | title | slug   | status  |
        | NAV-001 | Alice  | Nav C | c-nav  | PUBLISH |
        | NAV-002 | Alice  | Nav A | a-nav  | PUBLISH |
        | NAV-003 | Alice  | Nav B | b-nav  | PUBLISH |
      When 未認證用戶查詢導航列表，排序為 "slug" 順序為 "asc"
      Then 操作成功
      And 第 1 個導航的標題應為 "Nav A"
      And 第 2 個導航的標題應為 "Nav B"
      And 第 3 個導航的標題應為 "Nav C"

  # ==========================================================
  # 依狀態篩選 (status) — 需認證
  # ==========================================================

  Rule: 前置（權限）- 依狀態篩選需認證且有權限

    Example: Editor 可篩選 draft 導航
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author  | title      | status  |
        | NAV-001 | Charlie | Pub Nav    | PUBLISH |
        | NAV-002 | Charlie | Draft Nav  | DRAFT   |
        | NAV-003 | Charlie | Draft Nav2 | DRAFT   |
      When 用戶 "Charlie" 查詢導航列表，篩選狀態為 "draft"
      Then 操作成功
      And 查詢結果應包含 2 個導航

    Example: 未認證用戶無法篩選 draft 狀態
      When 未認證用戶查詢導航列表，篩選狀態為 "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援依關鍵字搜尋導航

    Example: 依關鍵字搜尋導航標題
      Given 系統中有以下導航：
        | id      | author | title        | status  |
        | NAV-001 | Alice  | Main Menu    | PUBLISH |
        | NAV-002 | Alice  | Footer Menu  | PUBLISH |
        | NAV-003 | Alice  | Sidebar Nav  | PUBLISH |
      When 未認證用戶查詢導航列表，搜尋 "Menu"
      Then 操作成功
      And 查詢結果應包含 2 個導航

    Example: 搜尋無結果時返回空陣列
      Given 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 未認證用戶查詢導航列表，搜尋 "Nonexistent"
      Then 操作成功
      And 查詢結果應包含 0 個導航

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 前置（context）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢列表
      When 未認證用戶查詢導航列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author  | title    | status  |
        | NAV-001 | Charlie | Main Nav | PUBLISH |
      When 用戶 "Charlie" 查詢導航列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個導航的 title 應包含 raw 欄位
