
Feature: 導覽選單列表
  作為 Administrator
  我想要查詢導覽選單列表
  以便管理網站上的所有導覽選單

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menus/#list-nav-menus

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢導覽選單列表
      When 未認證用戶查詢導覽選單列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法查詢導覽選單列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢導覽選單列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢導覽選單列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢導覽選單列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢導覽選單列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢導覽選單列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢導覽選單列表
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 查詢導覽選單列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回所有導覽選單，每頁 10 筆

    Example: Administrator 查詢導覽選單列表
      Given 系統中有以下導覽選單：
        | id      | name       | slug       | description    | auto_add |
        | MENU-01 | 主選單     | main-menu  | 網站主選單     | false    |
        | MENU-02 | 頁尾選單   | footer     | 頁尾導覽       | false    |
        | MENU-03 | 側邊欄     | sidebar    | 側邊欄選單     | true     |
      When 用戶 "Admin" 查詢導覽選單列表
      Then 操作成功
      And 查詢結果應包含 3 個導覽選單

    Example: 無導覽選單時回傳空列表
      When 用戶 "Admin" 查詢導覽選單列表
      Then 操作成功
      And 查詢結果應包含 0 個導覽選單

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含完整的導覽選單欄位

    Example: 導覽選單回應包含所有欄位
      Given 系統中有以下導覽選單：
        | id      | name     | slug      | description  | auto_add |
        | MENU-01 | 主選單   | main-menu | 網站主選單   | false    |
      And 導覽選單 "MENU-01" 的 locations 為 ["primary"]
      When 用戶 "Admin" 查詢導覽選單列表
      Then 操作成功
      And 第 1 個導覽選單應包含欄位 "id"
      And 第 1 個導覽選單應包含欄位 "name"
      And 第 1 個導覽選單應包含欄位 "slug"
      And 第 1 個導覽選單應包含欄位 "description"
      And 第 1 個導覽選單應包含欄位 "meta"
      And 第 1 個導覽選單應包含欄位 "locations"
      And 第 1 個導覽選單應包含欄位 "auto_add"

  # ==========================================================
  # 分頁 (page, per_page)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有 15 個導覽選單
      When 用戶 "Admin" 查詢導覽選單列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個導覽選單
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有 15 個導覽選單
      When 用戶 "Admin" 查詢導覽選單列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 個導覽選單

    Example: 預設每頁 10 筆
      Given 系統中有 15 個導覽選單
      When 用戶 "Admin" 查詢導覽選單列表
      Then 操作成功
      And 查詢結果應包含 10 個導覽選單

    Example: per_page 最大值為 100
      When 用戶 "Admin" 查詢導覽選單列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援依名稱搜尋

    Example: 依關鍵字搜尋導覽選單
      Given 系統中有以下導覽選單：
        | id      | name       | slug       |
        | MENU-01 | 主選單     | main-menu  |
        | MENU-02 | 頁尾選單   | footer     |
        | MENU-03 | 側邊欄選單 | sidebar    |
      When 用戶 "Admin" 查詢導覽選單列表，搜尋 "選單"
      Then 操作成功
      And 查詢結果應包含 3 個導覽選單

    Example: 搜尋無結果
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      When 用戶 "Admin" 查詢導覽選單列表，搜尋 "不存在"
      Then 操作成功
      And 查詢結果應包含 0 個導覽選單

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依名稱降序排列
      Given 系統中有以下導覽選單：
        | id      | name   | slug   |
        | MENU-01 | Alpha  | alpha  |
        | MENU-02 | Charlie| charlie|
        | MENU-03 | Bravo  | bravo  |
      When 用戶 "Admin" 查詢導覽選單列表，排序為 "name" 順序為 "desc"
      Then 操作成功
      And 第 1 個導覽選單的名稱應為 "Charlie"
      And 第 2 個導覽選單的名稱應為 "Bravo"
      And 第 3 個導覽選單的名稱應為 "Alpha"

    Example: 依 ID 升序排列
      Given 系統中有以下導覽選單：
        | id      | name   | slug   |
        | MENU-03 | Third  | third  |
        | MENU-01 | First  | first  |
        | MENU-02 | Second | second |
      When 用戶 "Admin" 查詢導覽選單列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 個導覽選單的名稱應為 "First"
      And 第 2 個導覽選單的名稱應為 "Second"
      And 第 3 個導覽選單的名稱應為 "Third"

  # ==========================================================
  # Include / Exclude
  # ==========================================================

  Rule: 後置（篩選）- 支援依導覽選單 ID 包含與排除

    Example: 僅包含指定導覽選單 ID
      Given 系統中有以下導覽選單：
        | id      | name   | slug   |
        | MENU-01 | Menu 1 | menu-1 |
        | MENU-02 | Menu 2 | menu-2 |
        | MENU-03 | Menu 3 | menu-3 |
      When 用戶 "Admin" 查詢導覽選單列表，include 為 ["MENU-01", "MENU-03"]
      Then 操作成功
      And 查詢結果應包含 2 個導覽選單

    Example: 排除指定導覽選單 ID
      Given 系統中有以下導覽選單：
        | id      | name   | slug   |
        | MENU-01 | Menu 1 | menu-1 |
        | MENU-02 | Menu 2 | menu-2 |
        | MENU-03 | Menu 3 | menu-3 |
      When 用戶 "Admin" 查詢導覽選單列表，exclude 為 ["MENU-02"]
      Then 操作成功
      And 查詢結果應包含 2 個導覽選單

  # ==========================================================
  # Slug 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援依 slug 篩選

    Example: 依 slug 篩選導覽選單
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
        | MENU-02 | 頁尾     | footer    |
      When 用戶 "Admin" 查詢導覽選單列表，slug 為 ["main-menu"]
      Then 操作成功
      And 查詢結果應包含 1 個導覽選單
      And 第 1 個導覽選單的名稱應為 "主選單"
