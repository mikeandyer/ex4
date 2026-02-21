Feature: 搜尋結果
  作為用戶
  我想要透過關鍵字搜尋網站內容
  以便快速找到相關的文章、頁面、分類或標籤

  # 參考: https://developer.wordpress.org/rest-api/reference/search-results/#list-search-results

  # ==========================================================
  # 基本搜尋
  # ==========================================================

  Rule: 後置（搜尋）- 可透過關鍵字搜尋公開內容

    Example: 搜尋文章標題
      Given 系統中有以下文章：
        | id       | author | title           | status  |
        | POST-001 | Alice  | NextJS Tutorial | PUBLISH |
        | POST-002 | Alice  | React Guide     | PUBLISH |
        | POST-003 | Alice  | NextJS Advanced | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "NextJS"
      Then 操作成功
      And 查詢結果應包含 2 筆搜尋結果

    Example: 搜尋結果包含必要欄位
      Given 系統中有以下文章：
        | id       | author | title           | status  |
        | POST-001 | Alice  | NextJS Tutorial | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "NextJS"
      Then 操作成功
      And 查詢結果應包含 1 筆搜尋結果
      And 第 1 筆結果應包含欄位 "id" 不為空
      And 第 1 筆結果應包含欄位 "title" 為 "NextJS Tutorial"
      And 第 1 筆結果應包含欄位 "url" 不為空
      And 第 1 筆結果應包含欄位 "type" 為 "post"
      And 第 1 筆結果應包含欄位 "subtype" 為 "post"

    Example: 已認證用戶亦可搜尋
      Given 用戶 "Alice" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title           | status  |
        | POST-001 | Alice  | NextJS Tutorial | PUBLISH |
      When 用戶 "Alice" 搜尋，關鍵字為 "NextJS"
      Then 操作成功
      And 查詢結果應包含 1 筆搜尋結果

  # ==========================================================
  # 僅搜尋公開內容
  # ==========================================================

  Rule: 後置（公開）- 搜尋結果僅包含已發布的公開內容

    Example: 不包含 draft 文章
      Given 系統中有以下文章：
        | id       | author | title           | status  |
        | POST-001 | Alice  | NextJS Tutorial | PUBLISH |
        | POST-002 | Alice  | NextJS Draft    | DRAFT   |
      When 未認證用戶搜尋，關鍵字為 "NextJS"
      Then 操作成功
      And 查詢結果應包含 1 筆搜尋結果
      And 第 1 筆結果應包含欄位 "title" 為 "NextJS Tutorial"

    Example: 不包含 private 文章
      Given 系統中有以下文章：
        | id       | author | title           | status  |
        | POST-001 | Alice  | NextJS Tutorial | PUBLISH |
        | POST-002 | Alice  | NextJS Private  | PRIVATE |
      When 未認證用戶搜尋，關鍵字為 "NextJS"
      Then 操作成功
      And 查詢結果應包含 1 筆搜尋結果

    Example: 不包含 trash 文章
      Given 系統中有以下文章：
        | id       | author | title           | status  |
        | POST-001 | Alice  | NextJS Tutorial | PUBLISH |
        | POST-002 | Alice  | NextJS Trashed  | TRASH   |
      When 未認證用戶搜尋，關鍵字為 "NextJS"
      Then 操作成功
      And 查詢結果應包含 1 筆搜尋結果

  # ==========================================================
  # search 參數必填
  # ==========================================================

  Rule: 前置（必填）- search 參數為必要條件

    Example: 未提供搜尋關鍵字應失敗
      When 未認證用戶搜尋，未提供關鍵字
      Then 操作失敗
      And 錯誤訊息應為 "search parameter is required"

    Example: 空字串搜尋應失敗
      When 未認證用戶搜尋，關鍵字為 ""
      Then 操作失敗
      And 錯誤訊息應為 "search parameter is required"

  # ==========================================================
  # 依 type 篩選
  # ==========================================================

  Rule: 後置（類型篩選）- 支援依 type 篩選搜尋範圍

    Example: 預設搜尋 post 類型
      Given 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-001 | Alice  | Tech Article | PUBLISH |
      And 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | Tech | tech |
      When 未認證用戶搜尋，關鍵字為 "Tech"
      Then 操作成功
      And 所有結果的 type 應為 "post"

    Example: 搜尋 term 類型（分類與標籤）
      Given 系統中有以下分類：
        | id     | name       | slug       |
        | CAT-01 | Technology | technology |
        | CAT-02 | Travel     | travel     |
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | TechJS | techjs |
      When 未認證用戶搜尋，關鍵字為 "Tech"，type 為 "term"
      Then 操作成功
      And 所有結果的 type 應為 "term"

    Example: 搜尋 post-format 類型
      When 未認證用戶搜尋，關鍵字為 "gallery"，type 為 "post-format"
      Then 操作成功
      And 所有結果的 type 應為 "post-format"

  # ==========================================================
  # 依 subtype 篩選
  # ==========================================================

  Rule: 後置（子類型篩選）- 支援依 subtype 進一步篩選

    Example: 篩選 subtype 為 post（僅搜尋文章，不含頁面）
      Given 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-001 | Alice  | NextJS Post  | PUBLISH |
      And 系統中有以下頁面：
        | id       | author | title        | status  |
        | PAGE-001 | Alice  | NextJS Page  | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "NextJS"，type 為 "post"，subtype 為 "post"
      Then 操作成功
      And 查詢結果應包含 1 筆搜尋結果
      And 第 1 筆結果應包含欄位 "subtype" 為 "post"

    Example: 篩選 subtype 為 page（僅搜尋頁面）
      Given 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-001 | Alice  | NextJS Post  | PUBLISH |
      And 系統中有以下頁面：
        | id       | author | title        | status  |
        | PAGE-001 | Alice  | NextJS Page  | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "NextJS"，type 為 "post"，subtype 為 "page"
      Then 操作成功
      And 查詢結果應包含 1 筆搜尋結果
      And 第 1 筆結果應包含欄位 "subtype" 為 "page"

    Example: 篩選 subtype 為 category
      Given 系統中有以下分類：
        | id     | name       | slug       |
        | CAT-01 | Technology | technology |
      And 系統中有以下標籤：
        | id     | name       | slug       |
        | TAG-01 | Technology | technology |
      When 未認證用戶搜尋，關鍵字為 "Technology"，type 為 "term"，subtype 為 "category"
      Then 操作成功
      And 所有結果的 subtype 應為 "category"

    Example: 篩選 subtype 為 post_tag
      Given 系統中有以下分類：
        | id     | name       | slug       |
        | CAT-01 | Technology | technology |
      And 系統中有以下標籤：
        | id     | name       | slug       |
        | TAG-01 | Technology | technology |
      When 未認證用戶搜尋，關鍵字為 "Technology"，type 為 "term"，subtype 為 "post_tag"
      Then 操作成功
      And 所有結果的 subtype 應為 "post_tag"

    Example: subtype=any 搜尋所有子類型
      Given 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-001 | Alice  | NextJS Post  | PUBLISH |
      And 系統中有以下頁面：
        | id       | author | title        | status  |
        | PAGE-001 | Alice  | NextJS Page  | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "NextJS"，type 為 "post"，subtype 為 "any"
      Then 操作成功
      And 查詢結果應包含 2 筆搜尋結果

  # ==========================================================
  # 分頁
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 預設每頁 10 筆
      Given 系統中有 15 篇已發布文章，標題皆包含 "Tutorial"
      When 未認證用戶搜尋，關鍵字為 "Tutorial"
      Then 操作成功
      And 查詢結果應包含 10 筆搜尋結果
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 2

    Example: 指定每頁筆數
      Given 系統中有 15 篇已發布文章，標題皆包含 "Tutorial"
      When 未認證用戶搜尋，關鍵字為 "Tutorial"，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆搜尋結果
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有 15 篇已發布文章，標題皆包含 "Tutorial"
      When 未認證用戶搜尋，關鍵字為 "Tutorial"，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 筆搜尋結果

    Example: per_page 最大值為 100
      When 未認證用戶搜尋，關鍵字為 "Tutorial"，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

    Example: 超出頁碼範圍回傳空結果
      Given 系統中有 5 篇已發布文章，標題皆包含 "Tutorial"
      When 未認證用戶搜尋，關鍵字為 "Tutorial"，page 為 99
      Then 操作成功
      And 查詢結果應包含 0 筆搜尋結果

  # ==========================================================
  # Include / Exclude
  # ==========================================================

  Rule: 後置（篩選）- 支援依 ID 包含與排除

    Example: 僅包含指定 ID
      Given 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | Tech Post 1 | PUBLISH |
        | POST-002 | Alice  | Tech Post 2 | PUBLISH |
        | POST-003 | Alice  | Tech Post 3 | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "Tech"，include 為 ["POST-001", "POST-003"]
      Then 操作成功
      And 查詢結果應包含 2 筆搜尋結果

    Example: 排除指定 ID
      Given 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | Tech Post 1 | PUBLISH |
        | POST-002 | Alice  | Tech Post 2 | PUBLISH |
        | POST-003 | Alice  | Tech Post 3 | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "Tech"，exclude 為 ["POST-002"]
      Then 操作成功
      And 查詢結果應包含 2 筆搜尋結果

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無符合條件時回傳空陣列

    Example: 搜尋無符合結果
      Given 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-001 | Alice  | React Guide  | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "Nonexistent"
      Then 操作成功
      And 查詢結果應包含 0 筆搜尋結果

  # ==========================================================
  # Context
  # ==========================================================

  Rule: 後置（context）- 支援 view 與 embed context

    Example: view context 回傳完整搜尋欄位
      Given 系統中有以下文章：
        | id       | author | title           | status  |
        | POST-001 | Alice  | NextJS Tutorial | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "NextJS"，context 為 "view"
      Then 操作成功
      And 第 1 筆結果應包含欄位 "id"
      And 第 1 筆結果應包含欄位 "title"
      And 第 1 筆結果應包含欄位 "url"
      And 第 1 筆結果應包含欄位 "type"
      And 第 1 筆結果應包含欄位 "subtype"

    Example: embed context 回傳精簡欄位
      Given 系統中有以下文章：
        | id       | author | title           | status  |
        | POST-001 | Alice  | NextJS Tutorial | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "NextJS"，context 為 "embed"
      Then 操作成功
      And 第 1 筆結果應包含欄位 "id"
      And 第 1 筆結果應包含欄位 "title"
      And 第 1 筆結果應包含欄位 "url"

  # ==========================================================
  # 跨內容類型搜尋
  # ==========================================================

  Rule: 後置（跨類型）- 搜尋可涵蓋文章與頁面

    Example: subtype=any 同時搜尋文章和頁面
      Given 系統中有以下文章：
        | id       | author | title            | status  |
        | POST-001 | Alice  | WordPress Guide  | PUBLISH |
      And 系統中有以下頁面：
        | id       | author | title            | status  |
        | PAGE-001 | Alice  | WordPress About  | PUBLISH |
      When 未認證用戶搜尋，關鍵字為 "WordPress"，type 為 "post"，subtype 為 "any"
      Then 操作成功
      And 查詢結果應包含 2 筆搜尋結果
