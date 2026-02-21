
Feature: 選單項目列表
  作為 Administrator
  我想要查詢選單項目列表
  以便管理導覽選單中的所有項目

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-items/#list-nav-menu-items

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢選單項目列表
      When 未認證用戶查詢選單項目列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法查詢選單項目列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢選單項目列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢選單項目列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢選單項目列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢選單項目列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢選單項目列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢選單項目列表
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 查詢選單項目列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回所有選單項目，每頁 100 筆

    Example: Administrator 查詢選單項目列表
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                       | type   | status  | menu_order |
        | ITEM-01 | 首頁     | https://example.com       | custom | publish | 1          |
        | ITEM-02 | 關於我們 | https://example.com/about | custom | publish | 2          |
        | ITEM-03 | 聯絡我們 | https://example.com/contact | custom | publish | 3        |
      When 用戶 "Admin" 查詢選單項目列表
      Then 操作成功
      And 查詢結果應包含 3 個選單項目

    Example: 無選單項目時回傳空列表
      When 用戶 "Admin" 查詢選單項目列表
      Then 操作成功
      And 查詢結果應包含 0 個選單項目

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含完整的選單項目欄位

    Example: 選單項目回應包含所有欄位
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | object | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | custom | publish | 1          |
      When 用戶 "Admin" 查詢選單項目列表
      Then 操作成功
      And 第 1 個選單項目應包含欄位 "id"
      And 第 1 個選單項目應包含欄位 "title"
      And 第 1 個選單項目應包含欄位 "url"
      And 第 1 個選單項目應包含欄位 "status"
      And 第 1 個選單項目應包含欄位 "attr_title"
      And 第 1 個選單項目應包含欄位 "description"
      And 第 1 個選單項目應包含欄位 "type"
      And 第 1 個選單項目應包含欄位 "type_label"
      And 第 1 個選單項目應包含欄位 "object"
      And 第 1 個選單項目應包含欄位 "object_id"
      And 第 1 個選單項目應包含欄位 "parent"
      And 第 1 個選單項目應包含欄位 "menu_order"
      And 第 1 個選單項目應包含欄位 "target"
      And 第 1 個選單項目應包含欄位 "classes"
      And 第 1 個選單項目應包含欄位 "meta"
      And 第 1 個選單項目應包含欄位 "menus"

  # ==========================================================
  # 依選單 ID 篩選 (menus)
  # ==========================================================

  Rule: 後置（篩選）- 支援依選單 ID 篩選

    Example: 僅返回指定選單的項目
      Given 系統中有以下導覽選單：
        | id      | name       | slug       |
        | MENU-01 | 主選單     | main-menu  |
        | MENU-02 | 頁尾選單   | footer     |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
      And 導覽選單 "MENU-02" 包含以下選單項目：
        | id      | title    | url                       | type   | status  | menu_order |
        | ITEM-02 | 隱私政策 | https://example.com/privacy | custom | publish | 1        |
      When 用戶 "Admin" 查詢選單項目列表，menus 為 "MENU-01"
      Then 操作成功
      And 查詢結果應包含 1 個選單項目
      And 第 1 個選單項目的標題應為 "首頁"

  # ==========================================================
  # 依狀態篩選 (status)
  # ==========================================================

  Rule: 後置（篩選）- 支援依狀態篩選

    Example: 依 publish 狀態篩選選單項目
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title  | url                 | type   | status  | menu_order |
        | ITEM-01 | 首頁   | https://example.com | custom | publish | 1          |
        | ITEM-02 | 草稿   | https://example.com/draft | custom | draft | 2        |
      When 用戶 "Admin" 查詢選單項目列表，status 為 "publish"
      Then 操作成功
      And 查詢結果應包含 1 個選單項目

  # ==========================================================
  # 分頁 (page, per_page)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 有 15 個選單項目
      When 用戶 "Admin" 查詢選單項目列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個選單項目
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 有 15 個選單項目
      When 用戶 "Admin" 查詢選單項目列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 個選單項目

    Example: per_page 最大值為 100
      When 用戶 "Admin" 查詢選單項目列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依 menu_order 升序排列
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                       | type   | status  | menu_order |
        | ITEM-01 | 第三項   | https://example.com/third | custom | publish | 3          |
        | ITEM-02 | 第一項   | https://example.com/first | custom | publish | 1          |
        | ITEM-03 | 第二項   | https://example.com/second| custom | publish | 2          |
      When 用戶 "Admin" 查詢選單項目列表，排序為 "menu_order" 順序為 "asc"
      Then 操作成功
      And 第 1 個選單項目的標題應為 "第一項"
      And 第 2 個選單項目的標題應為 "第二項"
      And 第 3 個選單項目的標題應為 "第三項"

    Example: 依 ID 降序排列
      Given 系統中有以下導覽選單：
        | id      | name     | slug      |
        | MENU-01 | 主選單   | main-menu |
      And 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                 | type   | status  | menu_order |
        | ITEM-01 | First    | https://example.com | custom | publish | 1          |
        | ITEM-02 | Second   | https://example.com | custom | publish | 2          |
        | ITEM-03 | Third    | https://example.com | custom | publish | 3          |
      When 用戶 "Admin" 查詢選單項目列表，排序為 "id" 順序為 "desc"
      Then 操作成功
      And 第 1 個選單項目的標題應為 "Third"
      And 第 2 個選單項目的標題應為 "Second"
      And 第 3 個選單項目的標題應為 "First"
