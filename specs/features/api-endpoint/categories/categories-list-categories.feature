Feature: 分類列表
  作為用戶
  我想要查詢分類列表
  以便瀏覽網站上的所有分類

  # 參考: https://developer.wordpress.org/rest-api/reference/categories/#list-categories

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回所有分類，依名稱升序，每頁 10 筆

    Example: 未認證用戶查詢分類列表
      Given 系統中有以下分類：
        | id     | name     | slug     | description    | parent | count |
        | CAT-01 | 技術     | tech     | 技術文章       | 0      | 5     |
        | CAT-02 | 生活     | life     | 生活文章       | 0      | 3     |
        | CAT-03 | 未分類   | uncategorized | 預設分類 | 0      | 0     |
      When 未認證用戶查詢分類列表
      Then 操作成功
      And 查詢結果應包含 3 個分類

    Example: 分類預設依名稱升序排列
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | CSS    | css    | 0      |
        | CAT-02 | React  | react  | 0      |
        | CAT-03 | HTML   | html   | 0      |
      When 未認證用戶查詢分類列表
      Then 操作成功
      And 第 1 個分類的名稱應為 "CSS"
      And 第 2 個分類的名稱應為 "HTML"
      And 第 3 個分類的名稱應為 "React"

  # ==========================================================
  # 分頁 (page, per_page)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有 15 個分類
      When 未認證用戶查詢分類列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個分類
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有 15 個分類
      When 未認證用戶查詢分類列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 個分類

    Example: 預設每頁 10 筆
      Given 系統中有 15 個分類
      When 未認證用戶查詢分類列表
      Then 操作成功
      And 查詢結果應包含 10 個分類

    Example: per_page 最大值為 100
      When 未認證用戶查詢分類列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援依名稱搜尋

    Example: 依關鍵字搜尋分類
      Given 系統中有以下分類：
        | id     | name         | slug         | parent |
        | CAT-01 | JavaScript   | javascript   | 0      |
        | CAT-02 | TypeScript   | typescript   | 0      |
        | CAT-03 | Python       | python       | 0      |
      When 未認證用戶查詢分類列表，搜尋 "Script"
      Then 操作成功
      And 查詢結果應包含 2 個分類

    Example: 搜尋無結果
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | React  | react  | 0      |
      When 未認證用戶查詢分類列表，搜尋 "Angular"
      Then 操作成功
      And 查詢結果應包含 0 個分類

  # ==========================================================
  # 依父分類篩選 (parent)
  # ==========================================================

  Rule: 後置（篩選）- 支援依父分類篩選

    Example: 僅返回頂層分類
      Given 系統中有以下分類：
        | id     | name       | slug       | parent |
        | CAT-01 | 技術       | tech       | 0      |
        | CAT-02 | 前端       | frontend   | CAT-01 |
        | CAT-03 | 後端       | backend    | CAT-01 |
        | CAT-04 | 生活       | life       | 0      |
      When 未認證用戶查詢分類列表，parent 為 0
      Then 操作成功
      And 查詢結果應包含 2 個分類

    Example: 僅返回指定父分類下的子分類
      Given 系統中有以下分類：
        | id     | name       | slug       | parent |
        | CAT-01 | 技術       | tech       | 0      |
        | CAT-02 | 前端       | frontend   | CAT-01 |
        | CAT-03 | 後端       | backend    | CAT-01 |
        | CAT-04 | 生活       | life       | 0      |
      When 未認證用戶查詢分類列表，parent 為 "CAT-01"
      Then 操作成功
      And 查詢結果應包含 2 個分類
      And 第 1 個分類的名稱應為 "前端"

  # ==========================================================
  # hide_empty 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援隱藏空分類

    Example: hide_empty=true 僅返回有文章的分類
      Given 系統中有以下分類：
        | id     | name     | slug     | parent | count |
        | CAT-01 | 技術     | tech     | 0      | 5     |
        | CAT-02 | 生活     | life     | 0      | 0     |
        | CAT-03 | 旅遊     | travel   | 0      | 3     |
      When 未認證用戶查詢分類列表，hide_empty 為 true
      Then 操作成功
      And 查詢結果應包含 2 個分類

    Example: hide_empty=false 返回所有分類（含空分類）
      Given 系統中有以下分類：
        | id     | name     | slug     | parent | count |
        | CAT-01 | 技術     | tech     | 0      | 5     |
        | CAT-02 | 生活     | life     | 0      | 0     |
      When 未認證用戶查詢分類列表，hide_empty 為 false
      Then 操作成功
      And 查詢結果應包含 2 個分類

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依名稱降序排列
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | Alpha  | alpha  | 0      |
        | CAT-02 | Charlie| charlie| 0      |
        | CAT-03 | Bravo  | bravo  | 0      |
      When 未認證用戶查詢分類列表，排序為 "name" 順序為 "desc"
      Then 操作成功
      And 第 1 個分類的名稱應為 "Charlie"
      And 第 2 個分類的名稱應為 "Bravo"
      And 第 3 個分類的名稱應為 "Alpha"

    Example: 依 ID 升序排列
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-03 | Third  | third  | 0      |
        | CAT-01 | First  | first  | 0      |
        | CAT-02 | Second | second | 0      |
      When 未認證用戶查詢分類列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 個分類的名稱應為 "First"
      And 第 2 個分類的名稱應為 "Second"
      And 第 3 個分類的名稱應為 "Third"

    Example: 依 slug 排序
      Given 系統中有以下分類：
        | id     | name     | slug      | parent |
        | CAT-01 | Cat C    | c-cat     | 0      |
        | CAT-02 | Cat A    | a-cat     | 0      |
        | CAT-03 | Cat B    | b-cat     | 0      |
      When 未認證用戶查詢分類列表，排序為 "slug" 順序為 "asc"
      Then 操作成功
      And 第 1 個分類的名稱應為 "Cat A"
      And 第 2 個分類的名稱應為 "Cat B"
      And 第 3 個分類的名稱應為 "Cat C"

    Example: 依 count 降序排列
      Given 系統中有以下分類：
        | id     | name   | slug   | parent | count |
        | CAT-01 | Few    | few    | 0      | 2     |
        | CAT-02 | Many   | many   | 0      | 10    |
        | CAT-03 | Some   | some   | 0      | 5     |
      When 未認證用戶查詢分類列表，排序為 "count" 順序為 "desc"
      Then 操作成功
      And 第 1 個分類的名稱應為 "Many"
      And 第 2 個分類的名稱應為 "Some"
      And 第 3 個分類的名稱應為 "Few"

    Example: 依 description 排序
      Given 系統中有以下分類：
        | id     | name   | slug   | description | parent |
        | CAT-01 | Cat A  | cat-a  | Zulu        | 0      |
        | CAT-02 | Cat B  | cat-b  | Alpha       | 0      |
        | CAT-03 | Cat C  | cat-c  | Mike        | 0      |
      When 未認證用戶查詢分類列表，排序為 "description" 順序為 "asc"
      Then 操作成功
      And 第 1 個分類的名稱應為 "Cat B"
      And 第 2 個分類的名稱應為 "Cat C"
      And 第 3 個分類的名稱應為 "Cat A"

  # ==========================================================
  # Include / Exclude
  # ==========================================================

  Rule: 後置（篩選）- 支援依分類 ID 包含與排除

    Example: 僅包含指定分類 ID
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | Cat 1  | cat-1  | 0      |
        | CAT-02 | Cat 2  | cat-2  | 0      |
        | CAT-03 | Cat 3  | cat-3  | 0      |
      When 未認證用戶查詢分類列表，include 為 ["CAT-01", "CAT-03"]
      Then 操作成功
      And 查詢結果應包含 2 個分類

    Example: 排除指定分類 ID
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | Cat 1  | cat-1  | 0      |
        | CAT-02 | Cat 2  | cat-2  | 0      |
        | CAT-03 | Cat 3  | cat-3  | 0      |
      When 未認證用戶查詢分類列表，exclude 為 ["CAT-02"]
      Then 操作成功
      And 查詢結果應包含 2 個分類

  # ==========================================================
  # Slug 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援依 slug 篩選

    Example: 依 slug 篩選分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
        | CAT-02 | 生活   | life   | 0      |
      When 未認證用戶查詢分類列表，slug 為 ["tech"]
      Then 操作成功
      And 查詢結果應包含 1 個分類
      And 第 1 個分類的名稱應為 "技術"

  # ==========================================================
  # 依文章篩選 (post)
  # ==========================================================

  Rule: 後置（篩選）- 支援依文章篩選關聯分類

    Example: 僅返回指定文章關聯的分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
        | CAT-02 | 生活   | life   | 0      |
        | CAT-03 | 旅遊   | travel | 0      |
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Tech Post | PUBLISH |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      And 文章 "POST-001" 關聯分類 "CAT-02"
      When 未認證用戶查詢分類列表，post 為 "POST-001"
      Then 操作成功
      And 查詢結果應包含 2 個分類

  # ==========================================================
  # orderby=include
  # ==========================================================

  Rule: 後置（排序）- orderby=include 按照 include 陣列順序排列

    Example: 依 include 陣列順序排列
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | First  | first  | 0      |
        | CAT-02 | Second | second | 0      |
        | CAT-03 | Third  | third  | 0      |
      When 未認證用戶查詢分類列表，include 為 ["CAT-03", "CAT-01", "CAT-02"]，排序為 "include"
      Then 操作成功
      And 第 1 個分類的名稱應為 "Third"
      And 第 2 個分類的名稱應為 "First"
      And 第 3 個分類的名稱應為 "Second"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 前置（context）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢列表
      When 未認證用戶查詢分類列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 查詢分類列表，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含 1 個分類
