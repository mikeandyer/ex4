Feature: 標籤列表
  作為用戶
  我想要查詢標籤列表
  以便瀏覽網站上的所有標籤

  # 參考: https://developer.wordpress.org/rest-api/reference/tags/#list-tags

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回所有標籤，依名稱升序，每頁 10 筆

    Example: 未認證用戶查詢標籤列表
      Given 系統中有以下標籤：
        | id     | name     | slug     | description  | count |
        | TAG-01 | NextJS   | nextjs   | NextJS 框架  | 5     |
        | TAG-02 | React    | react    | React 框架   | 3     |
        | TAG-03 | Vue      | vue      | Vue 框架     | 0     |
      When 未認證用戶查詢標籤列表
      Then 操作成功
      And 查詢結果應包含 3 個標籤

    Example: 標籤預設依名稱升序排列
      Given 系統中有以下標籤：
        | id     | name     | slug     |
        | TAG-01 | CSS      | css      |
        | TAG-02 | React    | react    |
        | TAG-03 | HTML     | html     |
      When 未認證用戶查詢標籤列表
      Then 操作成功
      And 第 1 個標籤的名稱應為 "CSS"
      And 第 2 個標籤的名稱應為 "HTML"
      And 第 3 個標籤的名稱應為 "React"

  # ==========================================================
  # 分頁 (page, per_page)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有 15 個標籤
      When 未認證用戶查詢標籤列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個標籤
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有 15 個標籤
      When 未認證用戶查詢標籤列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 個標籤

    Example: 預設每頁 10 筆
      Given 系統中有 15 個標籤
      When 未認證用戶查詢標籤列表
      Then 操作成功
      And 查詢結果應包含 10 個標籤

    Example: per_page 最大值為 100
      When 未認證用戶查詢標籤列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援依名稱搜尋

    Example: 依關鍵字搜尋標籤
      Given 系統中有以下標籤：
        | id     | name         | slug         |
        | TAG-01 | JavaScript   | javascript   |
        | TAG-02 | TypeScript   | typescript   |
        | TAG-03 | Python       | python       |
      When 未認證用戶查詢標籤列表，搜尋 "Script"
      Then 操作成功
      And 查詢結果應包含 2 個標籤

    Example: 搜尋無結果
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | React  | react  |
      When 未認證用戶查詢標籤列表，搜尋 "Angular"
      Then 操作成功
      And 查詢結果應包含 0 個標籤

  # ==========================================================
  # hide_empty 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援隱藏空標籤

    Example: hide_empty=true 僅返回有文章的標籤
      Given 系統中有以下標籤：
        | id     | name     | slug     | count |
        | TAG-01 | NextJS   | nextjs   | 5     |
        | TAG-02 | React    | react    | 0     |
        | TAG-03 | Vue      | vue      | 3     |
      When 未認證用戶查詢標籤列表，hide_empty 為 true
      Then 操作成功
      And 查詢結果應包含 2 個標籤

    Example: hide_empty=false 返回所有標籤（含空標籤）
      Given 系統中有以下標籤：
        | id     | name     | slug     | count |
        | TAG-01 | NextJS   | nextjs   | 5     |
        | TAG-02 | React    | react    | 0     |
      When 未認證用戶查詢標籤列表，hide_empty 為 false
      Then 操作成功
      And 查詢結果應包含 2 個標籤

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依名稱降序排列
      Given 系統中有以下標籤：
        | id     | name    | slug    |
        | TAG-01 | Alpha   | alpha   |
        | TAG-02 | Charlie | charlie |
        | TAG-03 | Bravo   | bravo   |
      When 未認證用戶查詢標籤列表，排序為 "name" 順序為 "desc"
      Then 操作成功
      And 第 1 個標籤的名稱應為 "Charlie"
      And 第 2 個標籤的名稱應為 "Bravo"
      And 第 3 個標籤的名稱應為 "Alpha"

    Example: 依 ID 升序排列
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-03 | Third  | third  |
        | TAG-01 | First  | first  |
        | TAG-02 | Second | second |
      When 未認證用戶查詢標籤列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 個標籤的名稱應為 "First"
      And 第 2 個標籤的名稱應為 "Second"
      And 第 3 個標籤的名稱應為 "Third"

    Example: 依 slug 排序
      Given 系統中有以下標籤：
        | id     | name    | slug      |
        | TAG-01 | Tag C   | c-tag     |
        | TAG-02 | Tag A   | a-tag     |
        | TAG-03 | Tag B   | b-tag     |
      When 未認證用戶查詢標籤列表，排序為 "slug" 順序為 "asc"
      Then 操作成功
      And 第 1 個標籤的名稱應為 "Tag A"
      And 第 2 個標籤的名稱應為 "Tag B"
      And 第 3 個標籤的名稱應為 "Tag C"

    Example: 依 count 降序排列
      Given 系統中有以下標籤：
        | id     | name   | slug   | count |
        | TAG-01 | Few    | few    | 2     |
        | TAG-02 | Many   | many   | 10    |
        | TAG-03 | Some   | some   | 5     |
      When 未認證用戶查詢標籤列表，排序為 "count" 順序為 "desc"
      Then 操作成功
      And 第 1 個標籤的名稱應為 "Many"
      And 第 2 個標籤的名稱應為 "Some"
      And 第 3 個標籤的名稱應為 "Few"

    Example: 依 description 排序
      Given 系統中有以下標籤：
        | id     | name   | slug   | description |
        | TAG-01 | Tag A  | tag-a  | Zulu        |
        | TAG-02 | Tag B  | tag-b  | Alpha       |
        | TAG-03 | Tag C  | tag-c  | Mike        |
      When 未認證用戶查詢標籤列表，排序為 "description" 順序為 "asc"
      Then 操作成功
      And 第 1 個標籤的名稱應為 "Tag B"
      And 第 2 個標籤的名稱應為 "Tag C"
      And 第 3 個標籤的名稱應為 "Tag A"

  # ==========================================================
  # Include / Exclude
  # ==========================================================

  Rule: 後置（篩選）- 支援依標籤 ID 包含與排除

    Example: 僅包含指定標籤 ID
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | Tag 1  | tag-1  |
        | TAG-02 | Tag 2  | tag-2  |
        | TAG-03 | Tag 3  | tag-3  |
      When 未認證用戶查詢標籤列表，include 為 ["TAG-01", "TAG-03"]
      Then 操作成功
      And 查詢結果應包含 2 個標籤

    Example: 排除指定標籤 ID
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | Tag 1  | tag-1  |
        | TAG-02 | Tag 2  | tag-2  |
        | TAG-03 | Tag 3  | tag-3  |
      When 未認證用戶查詢標籤列表，exclude 為 ["TAG-02"]
      Then 操作成功
      And 查詢結果應包含 2 個標籤

  # ==========================================================
  # Slug 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援依 slug 篩選

    Example: 依 slug 篩選標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
        | TAG-02 | React  | react  |
      When 未認證用戶查詢標籤列表，slug 為 ["nextjs"]
      Then 操作成功
      And 查詢結果應包含 1 個標籤
      And 第 1 個標籤的名稱應為 "NextJS"

  # ==========================================================
  # 依文章篩選 (post)
  # ==========================================================

  Rule: 後置（篩選）- 支援依文章篩選關聯標籤

    Example: 僅返回指定文章關聯的標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
        | TAG-02 | React  | react  |
        | TAG-03 | Vue    | vue    |
      And 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | NextJS Post | PUBLISH |
      And 文章 "POST-001" 關聯標籤 "TAG-01"
      And 文章 "POST-001" 關聯標籤 "TAG-02"
      When 未認證用戶查詢標籤列表，post 為 "POST-001"
      Then 操作成功
      And 查詢結果應包含 2 個標籤

  # ==========================================================
  # orderby=include
  # ==========================================================

  Rule: 後置（排序）- orderby=include 按照 include 陣列順序排列

    Example: 依 include 陣列順序排列
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | First  | first  |
        | TAG-02 | Second | second |
        | TAG-03 | Third  | third  |
      When 未認證用戶查詢標籤列表，include 為 ["TAG-03", "TAG-01", "TAG-02"]，排序為 "include"
      Then 操作成功
      And 第 1 個標籤的名稱應為 "Third"
      And 第 2 個標籤的名稱應為 "First"
      And 第 3 個標籤的名稱應為 "Second"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 前置（context）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢列表
      When 未認證用戶查詢標籤列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 查詢標籤列表，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含 1 個標籤
