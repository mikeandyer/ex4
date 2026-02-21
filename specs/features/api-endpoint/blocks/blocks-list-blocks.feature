Feature: 區塊列表
  作為編輯以上角色的用戶
  我想要查詢可重複使用區塊列表
  以便瀏覽和管理網站上的所有可重複使用區塊

  # 參考: https://developer.wordpress.org/rest-api/reference/blocks/#list-blocks

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且為 Editor 以上

    Example: 未認證用戶無法查詢區塊列表
      When 未認證用戶查詢區塊列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢區塊列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢區塊列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢區塊列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢區塊列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢區塊列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢區塊列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回已發布區塊，依日期降序，每頁 10 筆

    Example: Editor 查詢區塊列表，僅返回已發布區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id       | author  | title           | status  | date                |
        | BLK-001  | Charlie | Published Block | PUBLISH | 2026-01-01T10:00:00 |
        | BLK-002  | Charlie | Draft Block     | DRAFT   | 2026-01-02T10:00:00 |
        | BLK-003  | Charlie | Another Pub     | PUBLISH | 2026-01-03T10:00:00 |
        | BLK-004  | Charlie | Private Block   | PRIVATE | 2026-01-04T10:00:00 |
      When 用戶 "Charlie" 查詢區塊列表
      Then 操作成功
      And 查詢結果應包含 2 個區塊
      And 第 1 個區塊的標題應為 "Another Pub"
      And 第 2 個區塊的標題應為 "Published Block"

    Example: Administrator 查詢區塊列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊：
        | id       | author | title       | status  | date                |
        | BLK-001  | Admin  | My Block    | PUBLISH | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 查詢區塊列表
      Then 操作成功
      And 查詢結果應包含 1 個區塊
      And 第 1 個區塊的 type 應為 "wp_block"

  # ==========================================================
  # 分頁 (page, per_page)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有 15 個已發布區塊
      When 用戶 "Charlie" 查詢區塊列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 個區塊
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有 15 個已發布區塊
      When 用戶 "Charlie" 查詢區塊列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 個區塊

    Example: 預設每頁 10 筆
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有 15 個已發布區塊
      When 用戶 "Charlie" 查詢區塊列表
      Then 操作成功
      And 查詢結果應包含 10 個區塊

    Example: per_page 最大值為 100
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢區塊列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援依關鍵字搜尋區塊

    Example: 依關鍵字搜尋區塊標題
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title          | status  |
        | BLK-001 | Charlie | CTA Button     | PUBLISH |
        | BLK-002 | Charlie | Hero Banner    | PUBLISH |
        | BLK-003 | Charlie | CTA Large      | PUBLISH |
      When 用戶 "Charlie" 查詢區塊列表，搜尋 "CTA"
      Then 操作成功
      And 查詢結果應包含 2 個區塊

    Example: 搜尋無結果時返回空陣列
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title       | status  |
        | BLK-001 | Charlie | Hero Banner | PUBLISH |
      When 用戶 "Charlie" 查詢區塊列表，搜尋 "Nonexistent"
      Then 操作成功
      And 查詢結果應包含 0 個區塊

  # ==========================================================
  # 依狀態篩選 (status)
  # ==========================================================

  Rule: 後置（篩選）- Editor 可依狀態篩選區塊

    Example: Editor 篩選 draft 區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title        | status  |
        | BLK-001 | Charlie | Pub Block    | PUBLISH |
        | BLK-002 | Charlie | Draft Block  | DRAFT   |
        | BLK-003 | Charlie | Draft Block2 | DRAFT   |
      When 用戶 "Charlie" 查詢區塊列表，篩選狀態為 "draft"
      Then 操作成功
      And 查詢結果應包含 2 個區塊

    Example: Editor 篩選 private 區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title         | status  |
        | BLK-001 | Charlie | Pub Block     | PUBLISH |
        | BLK-002 | Charlie | Private Block | PRIVATE |
      When 用戶 "Charlie" 查詢區塊列表，篩選狀態為 "private"
      Then 操作成功
      And 查詢結果應包含 1 個區塊
      And 第 1 個區塊的標題應為 "Private Block"

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依標題升序排列
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | Charlie    | PUBLISH |
        | BLK-002 | Charlie | Alpha      | PUBLISH |
        | BLK-003 | Charlie | Bravo      | PUBLISH |
      When 用戶 "Charlie" 查詢區塊列表，排序為 "title" 順序為 "asc"
      Then 操作成功
      And 第 1 個區塊的標題應為 "Alpha"
      And 第 2 個區塊的標題應為 "Bravo"
      And 第 3 個區塊的標題應為 "Charlie"

    Example: 依修改時間降序排列
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title  | status  | modified            |
        | BLK-001 | Charlie | Old    | PUBLISH | 2026-01-01T10:00:00 |
        | BLK-002 | Charlie | New    | PUBLISH | 2026-01-03T10:00:00 |
        | BLK-003 | Charlie | Middle | PUBLISH | 2026-01-02T10:00:00 |
      When 用戶 "Charlie" 查詢區塊列表，排序為 "modified" 順序為 "desc"
      Then 操作成功
      And 第 1 個區塊的標題應為 "New"
      And 第 2 個區塊的標題應為 "Middle"
      And 第 3 個區塊的標題應為 "Old"

    Example: 依 ID 升序排列
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title  | status  |
        | BLK-003 | Charlie | Third  | PUBLISH |
        | BLK-001 | Charlie | First  | PUBLISH |
        | BLK-002 | Charlie | Second | PUBLISH |
      When 用戶 "Charlie" 查詢區塊列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 個區塊的標題應為 "First"
      And 第 2 個區塊的標題應為 "Second"
      And 第 3 個區塊的標題應為 "Third"

    Example: 依 slug 升序排列
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title   | slug      | status  |
        | BLK-001 | Charlie | Block C | c-block   | PUBLISH |
        | BLK-002 | Charlie | Block A | a-block   | PUBLISH |
        | BLK-003 | Charlie | Block B | b-block   | PUBLISH |
      When 用戶 "Charlie" 查詢區塊列表，排序為 "slug" 順序為 "asc"
      Then 操作成功
      And 第 1 個區塊的標題應為 "Block A"
      And 第 2 個區塊的標題應為 "Block B"
      And 第 3 個區塊的標題應為 "Block C"

    Example: 搜尋時使用 relevance 排序
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title        | content            | status  |
        | BLK-001 | Charlie | CTA Button   | Click here         | PUBLISH |
        | BLK-002 | Charlie | Hero Section | CTA included here  | PUBLISH |
      When 用戶 "Charlie" 查詢區塊列表，搜尋 "CTA"，排序為 "relevance"
      Then 操作成功
      And 查詢結果應包含 2 個區塊

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 後置（context）- edit context 回傳完整欄位

    Example: Editor 使用 edit context 查詢列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title    | status  |
        | BLK-001 | Charlie | My Block | PUBLISH |
      When 用戶 "Charlie" 查詢區塊列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個區塊的 title 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title    | status  |
        | BLK-001 | Charlie | My Block | PUBLISH |
      When 用戶 "Charlie" 查詢區塊列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 個區塊應包含欄位 "id"
      And 查詢結果中第 1 個區塊應包含欄位 "title"
      And 查詢結果中第 1 個區塊應包含欄位 "slug"
      And 查詢結果中第 1 個區塊不應包含欄位 "content"
