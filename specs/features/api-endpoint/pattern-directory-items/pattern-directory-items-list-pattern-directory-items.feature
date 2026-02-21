Feature: 搜尋佈景模式目錄
  作為 Contributor 以上角色的用戶
  我想要搜尋 WordPress.org 佈景模式目錄
  以便找到可用的區塊佈景模式

  # 參考: https://developer.wordpress.org/rest-api/reference/pattern-directory-items/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_posts 能力

    Example: 未認證用戶無法搜尋佈景模式目錄
      When 未認證用戶搜尋佈景模式目錄
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法搜尋佈景模式目錄
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 搜尋佈景模式目錄
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- Contributor 以上角色可搜尋佈景模式目錄

    Example: Contributor 可搜尋佈景模式目錄
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And WordPress.org 佈景模式目錄中有以下模式：
        | id       | title          | slug           |
        | PAT-001  | Hero Section   | hero-section   |
        | PAT-002  | Call to Action | call-to-action |
      When 用戶 "Dave" 搜尋佈景模式目錄
      Then 操作成功
      And 查詢結果應包含 2 筆佈景模式

    Example: Author 可搜尋佈景模式目錄
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And WordPress.org 佈景模式目錄中有以下模式：
        | id       | title        | slug         |
        | PAT-001  | Hero Section | hero-section |
      When 用戶 "Alice" 搜尋佈景模式目錄
      Then 操作成功

    Example: Editor 可搜尋佈景模式目錄
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 搜尋佈景模式目錄
      Then 操作成功

    Example: Administrator 可搜尋佈景模式目錄
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 搜尋佈景模式目錄
      Then 操作成功

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含完整的佈景模式欄位

    Example: 搜尋結果包含完整佈景模式資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中有以下模式：
        | id      | title        | content              | categories | keywords | description       | viewport_width | block_types      | pattern_id |
        | PAT-001 | Hero Section | <!-- wp:cover -->    | featured   | hero,banner | A hero section | 1200           | core/cover       | 12345      |
      When 用戶 "Admin" 搜尋佈景模式目錄
      Then 操作成功
      And 查詢結果應包含 1 筆佈景模式
      And 第 1 筆佈景模式應包含欄位 "id" 為 "PAT-001"
      And 第 1 筆佈景模式應包含欄位 "title" 為 "Hero Section"
      And 第 1 筆佈景模式應包含欄位 "content" 不為空
      And 第 1 筆佈景模式應包含欄位 "categories" 不為空
      And 第 1 筆佈景模式應包含欄位 "keywords" 不為空
      And 第 1 筆佈景模式應包含欄位 "description" 為 "A hero section"
      And 第 1 筆佈景模式應包含欄位 "viewport_width" 為 1200
      And 第 1 筆佈景模式應包含欄位 "block_types" 不為空
      And 第 1 筆佈景模式應包含欄位 "pattern_id" 為 12345

  # ==========================================================
  # 關鍵字篩選 (keyword)
  # ==========================================================

  Rule: 後置（關鍵字篩選）- 支援依關鍵字篩選佈景模式

    Example: 依關鍵字篩選佈景模式
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中有以下模式：
        | id      | title          | keywords       |
        | PAT-001 | Hero Section   | hero,banner    |
        | PAT-002 | Footer         | footer,bottom  |
        | PAT-003 | Hero Banner    | hero,header    |
      When 用戶 "Admin" 搜尋佈景模式目錄，keyword 為 "hero"
      Then 操作成功
      And 查詢結果應包含 2 筆佈景模式

    Example: 關鍵字無符合結果時回傳空陣列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中沒有符合 keyword "xyznonexistent" 的模式
      When 用戶 "Admin" 搜尋佈景模式目錄，keyword 為 "xyznonexistent"
      Then 操作成功
      And 查詢結果應包含 0 筆佈景模式

  # ==========================================================
  # 分類篩選 (category)
  # ==========================================================

  Rule: 後置（分類篩選）- 支援依分類篩選佈景模式

    Example: 依分類篩選佈景模式
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中有以下模式：
        | id      | title          | categories      |
        | PAT-001 | Hero Section   | featured,header |
        | PAT-002 | Footer         | footer          |
        | PAT-003 | About Section  | featured        |
      When 用戶 "Admin" 搜尋佈景模式目錄，category 為 "featured"
      Then 操作成功
      And 查詢結果應包含 2 筆佈景模式

    Example: 分類無符合結果時回傳空陣列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中沒有符合 category "nonexistent" 的模式
      When 用戶 "Admin" 搜尋佈景模式目錄，category 為 "nonexistent"
      Then 操作成功
      And 查詢結果應包含 0 筆佈景模式

  # ==========================================================
  # 分頁
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 預設每頁 10 筆
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中有 15 筆佈景模式
      When 用戶 "Admin" 搜尋佈景模式目錄
      Then 操作成功
      And 查詢結果應包含 10 筆佈景模式
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 2

    Example: 指定每頁筆數
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中有 15 筆佈景模式
      When 用戶 "Admin" 搜尋佈景模式目錄，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆佈景模式
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中有 15 筆佈景模式
      When 用戶 "Admin" 搜尋佈景模式目錄，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 筆佈景模式

    Example: 超出頁碼範圍回傳空結果
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中有 5 筆佈景模式
      When 用戶 "Admin" 搜尋佈景模式目錄，page 為 99
      Then 操作成功
      And 查詢結果應包含 0 筆佈景模式

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無佈景模式時回傳空陣列

    Example: 目錄中無佈景模式
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 佈景模式目錄中無任何模式
      When 用戶 "Admin" 搜尋佈景模式目錄
      Then 操作成功
      And 查詢結果應包含 0 筆佈景模式
