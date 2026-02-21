Feature: 搜尋區塊目錄
  作為 Administrator
  我想要搜尋 WordPress.org 區塊目錄
  以便找到並安裝需要的區塊外掛

  # 參考: https://developer.wordpress.org/rest-api/reference/block-directory-items/#search-block-directory-items

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 install_plugins 能力

    Example: 未認證用戶無法搜尋區塊目錄
      When 未認證用戶搜尋區塊目錄，term 為 "carousel"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法搜尋區塊目錄
      Given 用戶 "Alice" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Alice" 搜尋區塊目錄，term 為 "carousel"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法搜尋區塊目錄
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 搜尋區塊目錄，term 為 "carousel"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法搜尋區塊目錄
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      When 用戶 "Charlie" 搜尋區塊目錄，term 為 "carousel"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法搜尋區塊目錄
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 搜尋區塊目錄，term 為 "carousel"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # term 參數必填
  # ==========================================================

  Rule: 前置（必填）- term 搜尋關鍵字為必要參數

    Example: 未提供 term 應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 搜尋區塊目錄，未提供 term
      Then 操作失敗
      And 錯誤訊息應為 "term parameter is required"

    Example: 空字串 term 應失敗
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 搜尋區塊目錄，term 為 ""
      Then 操作失敗
      And 錯誤訊息應為 "term parameter is required"

  # ==========================================================
  # 基本搜尋
  # ==========================================================

  Rule: 後置（搜尋）- Administrator 可搜尋 WordPress.org 區塊目錄

    Example: 搜尋區塊並取得結果
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有以下區塊：
        | name                    | title          | id              |
        | developer/carousel      | Carousel Block | developer-carousel |
        | developer/carousel-pro  | Carousel Pro   | developer-carousel-pro |
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "carousel"
      Then 操作成功
      And 查詢結果應包含 2 筆區塊

    Example: 搜尋結果包含完整區塊資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有以下區塊：
        | name               | title          | description         | id             | rating | rating_count | active_installs | author  |
        | developer/carousel | Carousel Block | A carousel block    | dev-carousel   | 90     | 150          | 5000            | DevTeam |
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "carousel"
      Then 操作成功
      And 查詢結果應包含 1 筆區塊
      And 第 1 筆區塊應包含欄位 "name" 為 "developer/carousel"
      And 第 1 筆區塊應包含欄位 "title" 為 "Carousel Block"
      And 第 1 筆區塊應包含欄位 "description" 為 "A carousel block"
      And 第 1 筆區塊應包含欄位 "id" 為 "dev-carousel"
      And 第 1 筆區塊應包含欄位 "rating" 為 90
      And 第 1 筆區塊應包含欄位 "rating_count" 為 150
      And 第 1 筆區塊應包含欄位 "active_installs" 為 5000
      And 第 1 筆區塊應包含欄位 "author" 為 "DevTeam"

    Example: 搜尋結果包含圖示與更新資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有以下區塊：
        | name               | title          | icon                           | last_updated        | humanized_updated |
        | developer/carousel | Carousel Block | https://example.com/icon.svg   | 2026-01-15T10:00:00 | 1 month ago       |
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "carousel"
      Then 操作成功
      And 第 1 筆區塊應包含欄位 "icon" 不為空
      And 第 1 筆區塊應包含欄位 "last_updated" 不為空
      And 第 1 筆區塊應包含欄位 "humanized_updated" 不為空

    Example: 搜尋結果包含作者統計資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有以下區塊：
        | name               | title          | author_block_rating | author_block_count |
        | developer/carousel | Carousel Block | 85                  | 12                 |
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "carousel"
      Then 操作成功
      And 第 1 筆區塊應包含欄位 "author_block_rating" 為 85
      And 第 1 筆區塊應包含欄位 "author_block_count" 為 12

  # ==========================================================
  # 分頁
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 預設每頁 10 筆
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有 15 筆符合 "slider" 的區塊
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "slider"
      Then 操作成功
      And 查詢結果應包含 10 筆區塊
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 2

    Example: 指定每頁筆數
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有 15 筆符合 "slider" 的區塊
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "slider"，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆區塊
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有 15 筆符合 "slider" 的區塊
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "slider"，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 筆區塊

    Example: 超出頁碼範圍回傳空結果
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有 5 筆符合 "slider" 的區塊
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "slider"，page 為 99
      Then 操作成功
      And 查詢結果應包含 0 筆區塊

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無符合條件時回傳空陣列

    Example: 搜尋無符合結果
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中沒有符合 "xyznonexistent" 的區塊
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "xyznonexistent"
      Then 操作成功
      And 查詢結果應包含 0 筆區塊

  # ==========================================================
  # Context
  # ==========================================================

  Rule: 後置（context）- 支援 view context

    Example: view context 回傳完整區塊資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有以下區塊：
        | name               | title          |
        | developer/carousel | Carousel Block |
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "carousel"，context 為 "view"
      Then 操作成功
      And 第 1 筆區塊應包含欄位 "name"
      And 第 1 筆區塊應包含欄位 "title"
      And 第 1 筆區塊應包含欄位 "description"
      And 第 1 筆區塊應包含欄位 "id"
      And 第 1 筆區塊應包含欄位 "rating"
      And 第 1 筆區塊應包含欄位 "rating_count"
      And 第 1 筆區塊應包含欄位 "active_installs"
      And 第 1 筆區塊應包含欄位 "author_block_rating"
      And 第 1 筆區塊應包含欄位 "author_block_count"
      And 第 1 筆區塊應包含欄位 "author"
      And 第 1 筆區塊應包含欄位 "icon"
      And 第 1 筆區塊應包含欄位 "last_updated"
      And 第 1 筆區塊應包含欄位 "humanized_updated"

  # ==========================================================
  # 各種搜尋關鍵字
  # ==========================================================

  Rule: 後置（搜尋）- 支援各種關鍵字搜尋

    Example: 依區塊功能搜尋
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有以下區塊：
        | name                 | title             |
        | developer/table      | Table Block       |
        | developer/pricing    | Pricing Table     |
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "table"
      Then 操作成功
      And 查詢結果應包含 2 筆區塊

    Example: 依作者名稱搜尋
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And WordPress.org 區塊目錄中有以下區塊：
        | name                  | title          | author   |
        | developer/slider      | Slider Block   | DevTeam  |
        | developer/accordion   | Accordion      | DevTeam  |
        | other/gallery         | Gallery Block  | OtherDev |
      When 用戶 "Admin" 搜尋區塊目錄，term 為 "DevTeam"
      Then 操作成功
      And 查詢結果應包含 2 筆區塊
