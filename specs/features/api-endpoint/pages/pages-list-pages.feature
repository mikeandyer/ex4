Feature: 頁面列表
  作為用戶
  我想要查詢頁面列表
  以便瀏覽網站上的所有頁面

  # 參考: https://developer.wordpress.org/rest-api/reference/pages/#list-pages

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回已發布頁面，依日期降序，每頁 10 筆

    Example: 未認證用戶查詢頁面列表，僅返回已發布頁面
      Given 系統中有以下頁面：
        | id       | author | title        | status  | date                 |
        | PAGE-001 | Alice  | Published 1  | PUBLISH | 2026-01-01T10:00:00  |
        | PAGE-002 | Alice  | Draft Page   | DRAFT   | 2026-01-02T10:00:00  |
        | PAGE-003 | Bob    | Published 2  | PUBLISH | 2026-01-03T10:00:00  |
        | PAGE-004 | Alice  | Private Page | PRIVATE | 2026-01-04T10:00:00  |
      When 未認證用戶查詢頁面列表
      Then 操作成功
      And 查詢結果應包含 2 個頁面
      And 第 1 個頁面的標題應為 "Published 2"
      And 第 2 個頁面的標題應為 "Published 1"

  # ==========================================================
  # 分頁 (page, per_page, offset)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有 15 個已發布頁面
      When 未認證用戶查詢頁面列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個頁面
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有 15 個已發布頁面
      When 未認證用戶查詢頁面列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 個頁面

    Example: 預設每頁 10 筆
      Given 系統中有 15 個已發布頁面
      When 未認證用戶查詢頁面列表
      Then 操作成功
      And 查詢結果應包含 10 個頁面

    Example: 使用 offset 跳過前 N 筆
      Given 系統中有 15 個已發布頁面
      When 未認證用戶查詢頁面列表，offset 為 5，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 10 個頁面

    Example: per_page 最大值為 100
      When 未認證用戶查詢頁面列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 依作者篩選 (author, author_exclude)
  # ==========================================================

  Rule: 後置（篩選）- 支援依作者篩選與排除

    Example: 依作者篩選頁面
      Given 系統中有以下頁面：
        | id       | author | title        | status  |
        | PAGE-001 | Alice  | Alice Page 1 | PUBLISH |
        | PAGE-002 | Bob    | Bob Page 1   | PUBLISH |
        | PAGE-003 | Alice  | Alice Page 2 | PUBLISH |
      When 未認證用戶查詢頁面列表，篩選作者為 "Alice"
      Then 操作成功
      And 查詢結果應包含 2 個頁面

    Example: 排除指定作者
      Given 系統中有以下頁面：
        | id       | author | title        | status  |
        | PAGE-001 | Alice  | Alice Page   | PUBLISH |
        | PAGE-002 | Bob    | Bob Page     | PUBLISH |
        | PAGE-003 | Charlie| Charlie Page | PUBLISH |
      When 未認證用戶查詢頁面列表，排除作者 "Alice"
      Then 操作成功
      And 查詢結果應包含 2 個頁面

  # ==========================================================
  # 依狀態篩選 (status) — 需認證
  # ==========================================================

  Rule: 前置（權限）- 依狀態篩選需認證且有權限

    Example: Author 可篩選自己的 draft 頁面
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title      | status |
        | PAGE-001 | Alice  | My Draft   | DRAFT  |
        | PAGE-002 | Alice  | My Pub     | PUBLISH|
        | PAGE-003 | Bob    | Bob Draft  | DRAFT  |
      When 用戶 "Alice" 查詢頁面列表，篩選狀態為 "draft"
      Then 操作成功
      And 查詢結果應包含 1 個頁面
      And 第 1 個頁面的標題應為 "My Draft"

    Example: Editor 可篩選所有人的 draft 頁面
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title       | status |
        | PAGE-001 | Alice  | Alice Draft | DRAFT  |
        | PAGE-002 | Bob    | Bob Draft   | DRAFT  |
        | PAGE-003 | Alice  | Published   | PUBLISH|
      When 用戶 "Charlie" 查詢頁面列表，篩選狀態為 "draft"
      Then 操作成功
      And 查詢結果應包含 2 個頁面

    Example: 未認證用戶無法篩選 draft 狀態
      When 未認證用戶查詢頁面列表，篩選狀態為 "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 搜尋 (search, search_columns)
  # ==========================================================

  Rule: 後置（搜尋）- 支援全文搜尋

    Example: 依關鍵字搜尋頁面標題
      Given 系統中有以下頁面：
        | id       | author | title          | content          | status  |
        | PAGE-001 | Alice  | About Us       | Company info     | PUBLISH |
        | PAGE-002 | Alice  | Contact Us     | Contact details  | PUBLISH |
        | PAGE-003 | Alice  | Privacy Policy | Privacy rules    | PUBLISH |
      When 未認證用戶查詢頁面列表，搜尋 "Us"
      Then 操作成功
      And 查詢結果應包含 2 個頁面

    Example: 依關鍵字搜尋頁面內容
      Given 系統中有以下頁面：
        | id       | author | title      | content                 | status  |
        | PAGE-001 | Alice  | Page One   | This is about privacy   | PUBLISH |
        | PAGE-002 | Alice  | Page Two   | This is about services  | PUBLISH |
      When 未認證用戶查詢頁面列表，搜尋 "privacy"
      Then 操作成功
      And 查詢結果應包含 1 個頁面

    Example: 限定搜尋欄位為 title
      Given 系統中有以下頁面：
        | id       | author | title      | content                 | status  |
        | PAGE-001 | Alice  | Page One   | This is about privacy   | PUBLISH |
        | PAGE-002 | Alice  | Privacy    | Something else          | PUBLISH |
      When 未認證用戶查詢頁面列表，搜尋 "Privacy"，search_columns 為 ["title"]
      Then 操作成功
      And 查詢結果應包含 1 個頁面
      And 第 1 個頁面的標題應為 "Privacy"

    Example: 搜尋時使用 relevance 排序
      Given 系統中有以下頁面：
        | id       | author | title          | content           | status  |
        | PAGE-001 | Alice  | Privacy Policy | Basic intro       | PUBLISH |
        | PAGE-002 | Alice  | About Us       | Privacy statement | PUBLISH |
      When 未認證用戶查詢頁面列表，搜尋 "Privacy"，排序為 "relevance"
      Then 操作成功
      And 查詢結果應包含 2 個頁面

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依標題升序排列
      Given 系統中有以下頁面：
        | id       | author | title    | status  |
        | PAGE-001 | Alice  | Contact  | PUBLISH |
        | PAGE-002 | Alice  | About    | PUBLISH |
        | PAGE-003 | Alice  | Services | PUBLISH |
      When 未認證用戶查詢頁面列表，排序為 "title" 順序為 "asc"
      Then 操作成功
      And 第 1 個頁面的標題應為 "About"
      And 第 2 個頁面的標題應為 "Contact"
      And 第 3 個頁面的標題應為 "Services"

    Example: 依修改時間降序排列
      Given 系統中有以下頁面：
        | id       | author | title  | status  | modified             |
        | PAGE-001 | Alice  | Old    | PUBLISH | 2026-01-01T10:00:00  |
        | PAGE-002 | Alice  | New    | PUBLISH | 2026-01-03T10:00:00  |
        | PAGE-003 | Alice  | Middle | PUBLISH | 2026-01-02T10:00:00  |
      When 未認證用戶查詢頁面列表，排序為 "modified" 順序為 "desc"
      Then 操作成功
      And 第 1 個頁面的標題應為 "New"
      And 第 2 個頁面的標題應為 "Middle"
      And 第 3 個頁面的標題應為 "Old"

    Example: 依 ID 排序
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-003 | Alice  | Third   | PUBLISH |
        | PAGE-001 | Alice  | First   | PUBLISH |
        | PAGE-002 | Alice  | Second  | PUBLISH |
      When 未認證用戶查詢頁面列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 個頁面的標題應為 "First"
      And 第 2 個頁面的標題應為 "Second"
      And 第 3 個頁面的標題應為 "Third"

    Example: 依 slug 排序
      Given 系統中有以下頁面：
        | id       | author | title    | slug     | status  |
        | PAGE-001 | Alice  | Page C   | c-page   | PUBLISH |
        | PAGE-002 | Alice  | Page A   | a-page   | PUBLISH |
        | PAGE-003 | Alice  | Page B   | b-page   | PUBLISH |
      When 未認證用戶查詢頁面列表，排序為 "slug" 順序為 "asc"
      Then 操作成功
      And 第 1 個頁面的標題應為 "Page A"
      And 第 2 個頁面的標題應為 "Page B"
      And 第 3 個頁面的標題應為 "Page C"

  # ==========================================================
  # Menu Order 排序
  # ==========================================================

  Rule: 後置（排序）- 支援依 menu_order 排序

    Example: 依 menu_order 升序排列
      Given 系統中有以下頁面：
        | id       | author | title    | menu_order | status  |
        | PAGE-001 | Alice  | Services | 3          | PUBLISH |
        | PAGE-002 | Alice  | About    | 1          | PUBLISH |
        | PAGE-003 | Alice  | Contact  | 2          | PUBLISH |
      When 未認證用戶查詢頁面列表，排序為 "menu_order" 順序為 "asc"
      Then 操作成功
      And 第 1 個頁面的標題應為 "About"
      And 第 2 個頁面的標題應為 "Contact"
      And 第 3 個頁面的標題應為 "Services"

    Example: 依 menu_order 降序排列
      Given 系統中有以下頁面：
        | id       | author | title    | menu_order | status  |
        | PAGE-001 | Alice  | Services | 3          | PUBLISH |
        | PAGE-002 | Alice  | About    | 1          | PUBLISH |
        | PAGE-003 | Alice  | Contact  | 2          | PUBLISH |
      When 未認證用戶查詢頁面列表，排序為 "menu_order" 順序為 "desc"
      Then 操作成功
      And 第 1 個頁面的標題應為 "Services"
      And 第 2 個頁面的標題應為 "Contact"
      And 第 3 個頁面的標題應為 "About"

  # ==========================================================
  # 日期範圍篩選 (after, before, modified_after, modified_before)
  # ==========================================================

  Rule: 後置（日期篩選）- 支援日期範圍篩選

    Example: 篩選指定日期之後發布的頁面
      Given 系統中有以下頁面：
        | id       | author | title  | status  | date                 |
        | PAGE-001 | Alice  | Old    | PUBLISH | 2026-01-01T10:00:00  |
        | PAGE-002 | Alice  | Mid    | PUBLISH | 2026-01-15T10:00:00  |
        | PAGE-003 | Alice  | New    | PUBLISH | 2026-02-01T10:00:00  |
      When 未認證用戶查詢頁面列表，after 為 "2026-01-10T00:00:00"
      Then 操作成功
      And 查詢結果應包含 2 個頁面

    Example: 篩選指定日期之前發布的頁面
      Given 系統中有以下頁面：
        | id       | author | title  | status  | date                 |
        | PAGE-001 | Alice  | Old    | PUBLISH | 2026-01-01T10:00:00  |
        | PAGE-002 | Alice  | Mid    | PUBLISH | 2026-01-15T10:00:00  |
        | PAGE-003 | Alice  | New    | PUBLISH | 2026-02-01T10:00:00  |
      When 未認證用戶查詢頁面列表，before 為 "2026-01-20T00:00:00"
      Then 操作成功
      And 查詢結果應包含 2 個頁面

    Example: 組合 after 和 before 篩選日期範圍
      Given 系統中有以下頁面：
        | id       | author | title  | status  | date                 |
        | PAGE-001 | Alice  | Old    | PUBLISH | 2026-01-01T10:00:00  |
        | PAGE-002 | Alice  | Mid    | PUBLISH | 2026-01-15T10:00:00  |
        | PAGE-003 | Alice  | New    | PUBLISH | 2026-02-01T10:00:00  |
      When 未認證用戶查詢頁面列表，after 為 "2026-01-10T00:00:00"，before 為 "2026-01-20T00:00:00"
      Then 操作成功
      And 查詢結果應包含 1 個頁面
      And 第 1 個頁面的標題應為 "Mid"

    Example: 篩選指定日期之後修改的頁面
      Given 系統中有以下頁面：
        | id       | author | title    | status  | modified             |
        | PAGE-001 | Alice  | Old Mod  | PUBLISH | 2026-01-01T10:00:00  |
        | PAGE-002 | Alice  | New Mod  | PUBLISH | 2026-02-01T10:00:00  |
      When 未認證用戶查詢頁面列表，modified_after 為 "2026-01-15T00:00:00"
      Then 操作成功
      And 查詢結果應包含 1 個頁面
      And 第 1 個頁面的標題應為 "New Mod"

  # ==========================================================
  # Include / Exclude 頁面 ID
  # ==========================================================

  Rule: 後置（篩選）- 支援依頁面 ID 包含與排除

    Example: 僅包含指定頁面 ID
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | Page 1  | PUBLISH |
        | PAGE-002 | Alice  | Page 2  | PUBLISH |
        | PAGE-003 | Alice  | Page 3  | PUBLISH |
      When 未認證用戶查詢頁面列表，include 為 ["PAGE-001", "PAGE-003"]
      Then 操作成功
      And 查詢結果應包含 2 個頁面

    Example: 排除指定頁面 ID
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | Page 1  | PUBLISH |
        | PAGE-002 | Alice  | Page 2  | PUBLISH |
        | PAGE-003 | Alice  | Page 3  | PUBLISH |
      When 未認證用戶查詢頁面列表，exclude 為 ["PAGE-002"]
      Then 操作成功
      And 查詢結果應包含 2 個頁面

  # ==========================================================
  # Slug 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援依 slug 篩選

    Example: 依 slug 篩選頁面
      Given 系統中有以下頁面：
        | id       | author | title   | slug       | status  |
        | PAGE-001 | Alice  | Page 1  | about-us   | PUBLISH |
        | PAGE-002 | Alice  | Page 2  | contact-us | PUBLISH |
      When 未認證用戶查詢頁面列表，slug 為 ["about-us"]
      Then 操作成功
      And 查詢結果應包含 1 個頁面
      And 第 1 個頁面的標題應為 "Page 1"

  # ==========================================================
  # 父頁面篩選 (parent, parent_exclude)
  # ==========================================================

  Rule: 後置（篩選）- 支援依父頁面篩選

    Example: 篩選指定父頁面的子頁面
      Given 系統中有以下頁面：
        | id       | author | title          | parent   | status  |
        | PAGE-001 | Alice  | Parent Page    |          | PUBLISH |
        | PAGE-002 | Alice  | Child Page 1   | PAGE-001 | PUBLISH |
        | PAGE-003 | Alice  | Child Page 2   | PAGE-001 | PUBLISH |
        | PAGE-004 | Alice  | Top Level Page |          | PUBLISH |
      When 未認證用戶查詢頁面列表，parent 為 ["PAGE-001"]
      Then 操作成功
      And 查詢結果應包含 2 個頁面

    Example: 篩選頂層頁面（無父頁面）
      Given 系統中有以下頁面：
        | id       | author | title          | parent   | status  |
        | PAGE-001 | Alice  | Parent Page    |          | PUBLISH |
        | PAGE-002 | Alice  | Child Page     | PAGE-001 | PUBLISH |
        | PAGE-003 | Alice  | Top Level Page |          | PUBLISH |
      When 未認證用戶查詢頁面列表，parent 為 [0]
      Then 操作成功
      And 查詢結果應包含 2 個頁面

    Example: 排除指定父頁面的子頁面
      Given 系統中有以下頁面：
        | id       | author | title          | parent   | status  |
        | PAGE-001 | Alice  | Parent Page    |          | PUBLISH |
        | PAGE-002 | Alice  | Child Page     | PAGE-001 | PUBLISH |
        | PAGE-003 | Alice  | Top Level Page |          | PUBLISH |
      When 未認證用戶查詢頁面列表，parent_exclude 為 ["PAGE-001"]
      Then 操作成功
      And 查詢結果應包含 2 個頁面

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 前置（context）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢列表
      When 未認證用戶查詢頁面列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | Page 1  | PUBLISH |
      When 用戶 "Charlie" 查詢頁面列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個頁面的 title 應包含 raw 欄位

  # ==========================================================
  # Include 排序 (orderby=include)
  # ==========================================================

  Rule: 後置（排序）- orderby=include 按照 include 陣列順序排列

    Example: 依 include 陣列順序排列
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | First   | PUBLISH |
        | PAGE-002 | Alice  | Second  | PUBLISH |
        | PAGE-003 | Alice  | Third   | PUBLISH |
      When 未認證用戶查詢頁面列表，include 為 ["PAGE-003", "PAGE-001", "PAGE-002"]，排序為 "include"
      Then 操作成功
      And 第 1 個頁面的標題應為 "Third"
      And 第 2 個頁面的標題應為 "First"
      And 第 3 個頁面的標題應為 "Second"
