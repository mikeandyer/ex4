Feature: 文章列表
  作為用戶
  我想要查詢文章列表
  以便瀏覽網站上的所有文章

  # 參考: https://developer.wordpress.org/rest-api/reference/posts/#list-posts

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回已發布文章，依日期降序，每頁 10 筆

    Example: 未認證用戶查詢文章列表，僅返回已發布文章
      Given 系統中有以下文章：
        | id       | author | title        | status  | date                 |
        | POST-001 | Alice  | Published 1  | PUBLISH | 2026-01-01T10:00:00  |
        | POST-002 | Alice  | Draft Post   | DRAFT   | 2026-01-02T10:00:00  |
        | POST-003 | Bob    | Published 2  | PUBLISH | 2026-01-03T10:00:00  |
        | POST-004 | Alice  | Private Post | PRIVATE | 2026-01-04T10:00:00  |
      When 未認證用戶查詢文章列表
      Then 操作成功
      And 查詢結果應包含 2 篇文章
      And 第 1 篇文章的標題應為 "Published 2"
      And 第 2 篇文章的標題應為 "Published 1"

  # ==========================================================
  # 分頁 (page, per_page, offset)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有 15 篇已發布文章
      When 未認證用戶查詢文章列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 篇文章
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有 15 篇已發布文章
      When 未認證用戶查詢文章列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 篇文章

    Example: 預設每頁 10 筆
      Given 系統中有 15 篇已發布文章
      When 未認證用戶查詢文章列表
      Then 操作成功
      And 查詢結果應包含 10 篇文章

    Example: 使用 offset 跳過前 N 筆
      Given 系統中有 15 篇已發布文章
      When 未認證用戶查詢文章列表，offset 為 5，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 10 篇文章

    Example: per_page 最大值為 100
      When 未認證用戶查詢文章列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 依作者篩選 (author, author_exclude)
  # ==========================================================

  Rule: 後置（篩選）- 支援依作者篩選與排除

    Example: 依作者篩選文章
      Given 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-001 | Alice  | Alice Post 1 | PUBLISH |
        | POST-002 | Bob    | Bob Post 1   | PUBLISH |
        | POST-003 | Alice  | Alice Post 2 | PUBLISH |
      When 未認證用戶查詢文章列表，篩選作者為 "Alice"
      Then 操作成功
      And 查詢結果應包含 2 篇文章

    Example: 排除指定作者
      Given 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-001 | Alice  | Alice Post   | PUBLISH |
        | POST-002 | Bob    | Bob Post     | PUBLISH |
        | POST-003 | Charlie| Charlie Post | PUBLISH |
      When 未認證用戶查詢文章列表，排除作者 "Alice"
      Then 操作成功
      And 查詢結果應包含 2 篇文章

  # ==========================================================
  # 依狀態篩選 (status) — 需認證
  # ==========================================================

  Rule: 前置（權限）- 依狀態篩選需認證且有權限

    Example: Author 可篩選自己的 draft 文章
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title      | status |
        | POST-001 | Alice  | My Draft   | DRAFT  |
        | POST-002 | Alice  | My Pub     | PUBLISH|
        | POST-003 | Bob    | Bob Draft  | DRAFT  |
      When 用戶 "Alice" 查詢文章列表，篩選狀態為 "draft"
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "My Draft"

    Example: Editor 可篩選所有人的 draft 文章
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title       | status |
        | POST-001 | Alice  | Alice Draft | DRAFT  |
        | POST-002 | Bob    | Bob Draft   | DRAFT  |
        | POST-003 | Alice  | Published   | PUBLISH|
      When 用戶 "Charlie" 查詢文章列表，篩選狀態為 "draft"
      Then 操作成功
      And 查詢結果應包含 2 篇文章

    Example: 未認證用戶無法篩選 draft 狀態
      When 未認證用戶查詢文章列表，篩選狀態為 "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 搜尋 (search, search_columns)
  # ==========================================================

  Rule: 後置（搜尋）- 支援全文搜尋

    Example: 依關鍵字搜尋文章標題
      Given 系統中有以下文章：
        | id       | author | title           | content           | status  |
        | POST-001 | Alice  | NextJS Tutorial | Learn NextJS      | PUBLISH |
        | POST-002 | Alice  | React Guide     | React basics      | PUBLISH |
        | POST-003 | Alice  | NextJS Advanced | Advanced patterns | PUBLISH |
      When 未認證用戶查詢文章列表，搜尋 "NextJS"
      Then 操作成功
      And 查詢結果應包含 2 篇文章

    Example: 依關鍵字搜尋文章內容
      Given 系統中有以下文章：
        | id       | author | title    | content              | status  |
        | POST-001 | Alice  | Post One | This is about NextJS | PUBLISH |
        | POST-002 | Alice  | Post Two | This is about Vue    | PUBLISH |
      When 未認證用戶查詢文章列表，搜尋 "NextJS"
      Then 操作成功
      And 查詢結果應包含 1 篇文章

    Example: 限定搜尋欄位為 title
      Given 系統中有以下文章：
        | id       | author | title    | content              | status  |
        | POST-001 | Alice  | Post One | This is about NextJS | PUBLISH |
        | POST-002 | Alice  | NextJS   | Something else       | PUBLISH |
      When 未認證用戶查詢文章列表，搜尋 "NextJS"，search_columns 為 ["title"]
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "NextJS"

    Example: 搜尋時使用 relevance 排序
      Given 系統中有以下文章：
        | id       | author | title           | content              | status  |
        | POST-001 | Alice  | NextJS Guide    | Basic intro          | PUBLISH |
        | POST-002 | Alice  | React Guide     | NextJS comparison    | PUBLISH |
      When 未認證用戶查詢文章列表，搜尋 "NextJS"，排序為 "relevance"
      Then 操作成功
      And 查詢結果應包含 2 篇文章

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依標題升序排列
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Charlie | PUBLISH |
        | POST-002 | Alice  | Alpha   | PUBLISH |
        | POST-003 | Alice  | Bravo   | PUBLISH |
      When 未認證用戶查詢文章列表，排序為 "title" 順序為 "asc"
      Then 操作成功
      And 第 1 篇文章的標題應為 "Alpha"
      And 第 2 篇文章的標題應為 "Bravo"
      And 第 3 篇文章的標題應為 "Charlie"

    Example: 依修改時間降序排列
      Given 系統中有以下文章：
        | id       | author | title  | status  | modified             |
        | POST-001 | Alice  | Old    | PUBLISH | 2026-01-01T10:00:00  |
        | POST-002 | Alice  | New    | PUBLISH | 2026-01-03T10:00:00  |
        | POST-003 | Alice  | Middle | PUBLISH | 2026-01-02T10:00:00  |
      When 未認證用戶查詢文章列表，排序為 "modified" 順序為 "desc"
      Then 操作成功
      And 第 1 篇文章的標題應為 "New"
      And 第 2 篇文章的標題應為 "Middle"
      And 第 3 篇文章的標題應為 "Old"

    Example: 依 ID 排序
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-003 | Alice  | Third   | PUBLISH |
        | POST-001 | Alice  | First   | PUBLISH |
        | POST-002 | Alice  | Second  | PUBLISH |
      When 未認證用戶查詢文章列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 篇文章的標題應為 "First"
      And 第 2 篇文章的標題應為 "Second"
      And 第 3 篇文章的標題應為 "Third"

    Example: 依 slug 排序
      Given 系統中有以下文章：
        | id       | author | title   | slug    | status  |
        | POST-001 | Alice  | Post C  | c-post  | PUBLISH |
        | POST-002 | Alice  | Post A  | a-post  | PUBLISH |
        | POST-003 | Alice  | Post B  | b-post  | PUBLISH |
      When 未認證用戶查詢文章列表，排序為 "slug" 順序為 "asc"
      Then 操作成功
      And 第 1 篇文章的標題應為 "Post A"
      And 第 2 篇文章的標題應為 "Post B"
      And 第 3 篇文章的標題應為 "Post C"

  # ==========================================================
  # 日期範圍篩選 (after, before, modified_after, modified_before)
  # ==========================================================

  Rule: 後置（日期篩選）- 支援日期範圍篩選

    Example: 篩選指定日期之後發布的文章
      Given 系統中有以下文章：
        | id       | author | title  | status  | date                 |
        | POST-001 | Alice  | Old    | PUBLISH | 2026-01-01T10:00:00  |
        | POST-002 | Alice  | Mid    | PUBLISH | 2026-01-15T10:00:00  |
        | POST-003 | Alice  | New    | PUBLISH | 2026-02-01T10:00:00  |
      When 未認證用戶查詢文章列表，after 為 "2026-01-10T00:00:00"
      Then 操作成功
      And 查詢結果應包含 2 篇文章

    Example: 篩選指定日期之前發布的文章
      Given 系統中有以下文章：
        | id       | author | title  | status  | date                 |
        | POST-001 | Alice  | Old    | PUBLISH | 2026-01-01T10:00:00  |
        | POST-002 | Alice  | Mid    | PUBLISH | 2026-01-15T10:00:00  |
        | POST-003 | Alice  | New    | PUBLISH | 2026-02-01T10:00:00  |
      When 未認證用戶查詢文章列表，before 為 "2026-01-20T00:00:00"
      Then 操作成功
      And 查詢結果應包含 2 篇文章

    Example: 組合 after 和 before 篩選日期範圍
      Given 系統中有以下文章：
        | id       | author | title  | status  | date                 |
        | POST-001 | Alice  | Old    | PUBLISH | 2026-01-01T10:00:00  |
        | POST-002 | Alice  | Mid    | PUBLISH | 2026-01-15T10:00:00  |
        | POST-003 | Alice  | New    | PUBLISH | 2026-02-01T10:00:00  |
      When 未認證用戶查詢文章列表，after 為 "2026-01-10T00:00:00"，before 為 "2026-01-20T00:00:00"
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "Mid"

    Example: 篩選指定日期之後修改的文章
      Given 系統中有以下文章：
        | id       | author | title    | status  | modified             |
        | POST-001 | Alice  | Old Mod  | PUBLISH | 2026-01-01T10:00:00  |
        | POST-002 | Alice  | New Mod  | PUBLISH | 2026-02-01T10:00:00  |
      When 未認證用戶查詢文章列表，modified_after 為 "2026-01-15T00:00:00"
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "New Mod"

  # ==========================================================
  # Include / Exclude 文章 ID
  # ==========================================================

  Rule: 後置（篩選）- 支援依文章 ID 包含與排除

    Example: 僅包含指定文章 ID
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Post 1  | PUBLISH |
        | POST-002 | Alice  | Post 2  | PUBLISH |
        | POST-003 | Alice  | Post 3  | PUBLISH |
      When 未認證用戶查詢文章列表，include 為 ["POST-001", "POST-003"]
      Then 操作成功
      And 查詢結果應包含 2 篇文章

    Example: 排除指定文章 ID
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Post 1  | PUBLISH |
        | POST-002 | Alice  | Post 2  | PUBLISH |
        | POST-003 | Alice  | Post 3  | PUBLISH |
      When 未認證用戶查詢文章列表，exclude 為 ["POST-002"]
      Then 操作成功
      And 查詢結果應包含 2 篇文章

  # ==========================================================
  # Slug 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援依 slug 篩選

    Example: 依 slug 篩選文章
      Given 系統中有以下文章：
        | id       | author | title   | slug      | status  |
        | POST-001 | Alice  | Post 1  | post-one  | PUBLISH |
        | POST-002 | Alice  | Post 2  | post-two  | PUBLISH |
      When 未認證用戶查詢文章列表，slug 為 ["post-one"]
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "Post 1"

  # ==========================================================
  # 置頂篩選 (sticky)
  # ==========================================================

  Rule: 後置（篩選）- 支援置頂文章篩選

    Example: 僅返回置頂文章
      Given 系統中有以下文章：
        | id       | author | title        | status  | sticky |
        | POST-001 | Alice  | Normal Post  | PUBLISH | false  |
        | POST-002 | Alice  | Sticky Post  | PUBLISH | true   |
        | POST-003 | Alice  | Another Norm | PUBLISH | false  |
      When 未認證用戶查詢文章列表，sticky 為 true
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "Sticky Post"

    Example: 僅返回非置頂文章
      Given 系統中有以下文章：
        | id       | author | title        | status  | sticky |
        | POST-001 | Alice  | Normal Post  | PUBLISH | false  |
        | POST-002 | Alice  | Sticky Post  | PUBLISH | true   |
      When 未認證用戶查詢文章列表，sticky 為 false
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "Normal Post"

  # ==========================================================
  # 分類法篩選 (categories, tags, tax_relation)
  # ==========================================================

  Rule: 後置（分類法）- 支援依分類和標籤篩選

    Example: 依分類篩選文章
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
        | CAT-02 | 生活 | life |
      And 系統中有以下文章：
        | id       | author | title      | status  |
        | POST-001 | Alice  | Tech Post  | PUBLISH |
        | POST-002 | Alice  | Life Post  | PUBLISH |
        | POST-003 | Alice  | Other Post | PUBLISH |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      And 文章 "POST-002" 關聯分類 "CAT-02"
      When 未認證用戶查詢文章列表，categories 為 ["CAT-01"]
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "Tech Post"

    Example: 排除指定分類
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
      And 系統中有以下文章：
        | id       | author | title      | status  |
        | POST-001 | Alice  | Tech Post  | PUBLISH |
        | POST-002 | Alice  | Other Post | PUBLISH |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      When 未認證用戶查詢文章列表，categories_exclude 為 ["CAT-01"]
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "Other Post"

    Example: 依標籤篩選文章
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      And 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | NextJS Post | PUBLISH |
        | POST-002 | Alice  | Vue Post    | PUBLISH |
      And 文章 "POST-001" 關聯標籤 "TAG-01"
      When 未認證用戶查詢文章列表，tags 為 ["TAG-01"]
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "NextJS Post"

    Example: 排除指定標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      And 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | NextJS Post | PUBLISH |
        | POST-002 | Alice  | Other Post  | PUBLISH |
      And 文章 "POST-001" 關聯標籤 "TAG-01"
      When 未認證用戶查詢文章列表，tags_exclude 為 ["TAG-01"]
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "Other Post"

    Example: tax_relation=AND 要求同時符合分類和標籤
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      And 系統中有以下文章：
        | id       | author | title      | status  |
        | POST-001 | Alice  | Both       | PUBLISH |
        | POST-002 | Alice  | Cat Only   | PUBLISH |
        | POST-003 | Alice  | Tag Only   | PUBLISH |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      And 文章 "POST-001" 關聯標籤 "TAG-01"
      And 文章 "POST-002" 關聯分類 "CAT-01"
      And 文章 "POST-003" 關聯標籤 "TAG-01"
      When 未認證用戶查詢文章列表，categories 為 ["CAT-01"]，tags 為 ["TAG-01"]，tax_relation 為 "AND"
      Then 操作成功
      And 查詢結果應包含 1 篇文章
      And 第 1 篇文章的標題應為 "Both"

    Example: tax_relation=OR 符合分類或標籤皆可
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      And 系統中有以下文章：
        | id       | author | title      | status  |
        | POST-001 | Alice  | Both       | PUBLISH |
        | POST-002 | Alice  | Cat Only   | PUBLISH |
        | POST-003 | Alice  | Tag Only   | PUBLISH |
        | POST-004 | Alice  | Neither    | PUBLISH |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      And 文章 "POST-001" 關聯標籤 "TAG-01"
      And 文章 "POST-002" 關聯分類 "CAT-01"
      And 文章 "POST-003" 關聯標籤 "TAG-01"
      When 未認證用戶查詢文章列表，categories 為 ["CAT-01"]，tags 為 ["TAG-01"]，tax_relation 為 "OR"
      Then 操作成功
      And 查詢結果應包含 3 篇文章

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 前置（context）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢列表
      When 未認證用戶查詢文章列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Post 1  | PUBLISH |
      When 用戶 "Charlie" 查詢文章列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 篇文章的 title 應包含 raw 欄位

  # ==========================================================
  # Include 排序 (orderby=include)
  # ==========================================================

  Rule: 後置（排序）- orderby=include 按照 include 陣列順序排列

    Example: 依 include 陣列順序排列
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | First   | PUBLISH |
        | POST-002 | Alice  | Second  | PUBLISH |
        | POST-003 | Alice  | Third   | PUBLISH |
      When 未認證用戶查詢文章列表，include 為 ["POST-003", "POST-001", "POST-002"]，排序為 "include"
      Then 操作成功
      And 第 1 篇文章的標題應為 "Third"
      And 第 2 篇文章的標題應為 "First"
      And 第 3 篇文章的標題應為 "Second"
