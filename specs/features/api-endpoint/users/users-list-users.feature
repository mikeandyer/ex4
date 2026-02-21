Feature: 用戶列表
  作為用戶
  我想要查詢用戶列表
  以便瀏覽網站上的所有用戶

  # 參考: https://developer.wordpress.org/rest-api/reference/users/#list-users

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 未認證用戶僅返回有已發布文章的作者，依 name 升序

    Example: 未認證用戶查詢用戶列表，僅返回有已發布文章的作者
      Given 系統中有以下用戶：
        | id      | username | name    | roles         |
        | USER-01 | alice    | Alice   | author        |
        | USER-02 | bob      | Bob     | editor        |
        | USER-03 | charlie  | Charlie | subscriber    |
        | USER-04 | dave     | Dave    | contributor   |
      And 用戶 "USER-01" 有已發布文章
      And 用戶 "USER-02" 有已發布文章
      And 用戶 "USER-03" 無已發布文章
      And 用戶 "USER-04" 無已發布文章
      When 未認證用戶查詢用戶列表
      Then 操作成功
      And 查詢結果應包含 2 位用戶
      And 第 1 位用戶的名稱應為 "Alice"
      And 第 2 位用戶的名稱應為 "Bob"

    Example: 未認證用戶查詢時僅返回公開欄位
      Given 系統中有以下用戶：
        | id      | username | name  | email           | roles  |
        | USER-01 | alice    | Alice | alice@test.com  | author |
      And 用戶 "USER-01" 有已發布文章
      When 未認證用戶查詢用戶列表
      Then 操作成功
      And 查詢結果中第 1 位用戶應包含欄位 "id"
      And 查詢結果中第 1 位用戶應包含欄位 "name"
      And 查詢結果中第 1 位用戶應包含欄位 "url"
      And 查詢結果中第 1 位用戶應包含欄位 "description"
      And 查詢結果中第 1 位用戶應包含欄位 "link"
      And 查詢結果中第 1 位用戶應包含欄位 "slug"
      And 查詢結果中第 1 位用戶應包含欄位 "avatar_urls"
      And 查詢結果中第 1 位用戶不應包含欄位 "email"
      And 查詢結果中第 1 位用戶不應包含欄位 "roles"
      And 查詢結果中第 1 位用戶不應包含欄位 "username"

  # ==========================================================
  # 認證用戶（Administrator）
  # ==========================================================

  Rule: 前置（權限）- Administrator 可查看所有用戶

    Example: Administrator 查詢用戶列表，返回所有用戶
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles         |
        | USER-01 | alice    | Alice   | author        |
        | USER-02 | bob      | Bob     | editor        |
        | USER-03 | charlie  | Charlie | subscriber    |
      When 用戶 "Admin" 查詢用戶列表
      Then 操作成功
      And 查詢結果應包含 3 位用戶

    Example: 非 Administrator 的已認證用戶僅返回有已發布文章的作者
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles      |
        | USER-01 | alice    | Alice   | author     |
        | USER-02 | bob      | Bob     | subscriber |
      And 用戶 "USER-01" 有已發布文章
      And 用戶 "USER-02" 無已發布文章
      When 用戶 "Alice" 查詢用戶列表
      Then 操作成功
      And 查詢結果應包含 1 位用戶

  # ==========================================================
  # 分頁 (page, per_page, offset)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有 15 位用戶
      When 用戶 "Admin" 查詢用戶列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 位用戶
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有 15 位用戶
      When 用戶 "Admin" 查詢用戶列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 位用戶

    Example: 預設每頁 10 筆
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有 15 位用戶
      When 用戶 "Admin" 查詢用戶列表
      Then 操作成功
      And 查詢結果應包含 10 位用戶

    Example: 使用 offset 跳過前 N 筆
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有 15 位用戶
      When 用戶 "Admin" 查詢用戶列表，offset 為 5，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 10 位用戶

    Example: per_page 最大值為 100
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢用戶列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援依關鍵字搜尋用戶

    Example: 依關鍵字搜尋用戶名稱
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username   | name        | roles  |
        | USER-01 | john_doe   | John Doe    | author |
        | USER-02 | jane_smith | Jane Smith  | author |
        | USER-03 | bob_jones  | Bob Jones   | author |
      When 用戶 "Admin" 查詢用戶列表，搜尋 "John"
      Then 操作成功
      And 查詢結果應包含 1 位用戶
      And 第 1 位用戶的名稱應為 "John Doe"

    Example: 搜尋匹配 username
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username   | name        | roles  |
        | USER-01 | john_doe   | John Doe    | author |
        | USER-02 | jane_smith | Jane Smith  | author |
      When 用戶 "Admin" 查詢用戶列表，搜尋 "jane"
      Then 操作成功
      And 查詢結果應包含 1 位用戶
      And 第 1 位用戶的名稱應為 "Jane Smith"

    Example: 搜尋匹配 email
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | email           | roles  |
        | USER-01 | alice    | Alice | alice@test.com  | author |
        | USER-02 | bob      | Bob   | bob@example.com | author |
      When 用戶 "Admin" 查詢用戶列表，搜尋 "test.com"
      Then 操作成功
      And 查詢結果應包含 1 位用戶
      And 第 1 位用戶的名稱應為 "Alice"

  # ==========================================================
  # 依角色篩選 (roles)
  # ==========================================================

  Rule: 前置（權限）- 依角色篩選需 Administrator 權限

    Example: Administrator 依角色篩選用戶
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles         |
        | USER-01 | alice    | Alice   | author        |
        | USER-02 | bob      | Bob     | editor        |
        | USER-03 | charlie  | Charlie | subscriber    |
        | USER-04 | dave     | Dave    | author        |
      When 用戶 "Admin" 查詢用戶列表，篩選角色為 "author"
      Then 操作成功
      And 查詢結果應包含 2 位用戶

    Example: Administrator 篩選多個角色
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles         |
        | USER-01 | alice    | Alice   | author        |
        | USER-02 | bob      | Bob     | editor        |
        | USER-03 | charlie  | Charlie | subscriber    |
      When 用戶 "Admin" 查詢用戶列表，篩選角色為 ["author", "editor"]
      Then 操作成功
      And 查詢結果應包含 2 位用戶

    Example: 非 Administrator 無法使用角色篩選
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢用戶列表，篩選角色為 "subscriber"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: 未認證用戶無法使用角色篩選
      When 未認證用戶查詢用戶列表，篩選角色為 "author"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 依 slug 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援依 slug 篩選

    Example: 依 slug 篩選用戶
      Given 系統中有以下用戶：
        | id      | username | name  | slug  | roles  |
        | USER-01 | alice    | Alice | alice | author |
        | USER-02 | bob      | Bob   | bob   | author |
      And 用戶 "USER-01" 有已發布文章
      And 用戶 "USER-02" 有已發布文章
      When 未認證用戶查詢用戶列表，slug 為 ["alice"]
      Then 操作成功
      And 查詢結果應包含 1 位用戶
      And 第 1 位用戶的名稱應為 "Alice"

  # ==========================================================
  # has_published_posts 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援 has_published_posts 篩選

    Example: 篩選有已發布文章的用戶
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles  |
        | USER-01 | alice    | Alice   | author |
        | USER-02 | bob      | Bob     | author |
        | USER-03 | charlie  | Charlie | author |
      And 用戶 "USER-01" 有已發布文章
      And 用戶 "USER-03" 有已發布文章
      And 用戶 "USER-02" 無已發布文章
      When 用戶 "Admin" 查詢用戶列表，has_published_posts 為 true
      Then 操作成功
      And 查詢結果應包含 2 位用戶

  # ==========================================================
  # Include / Exclude
  # ==========================================================

  Rule: 後置（篩選）- 支援依用戶 ID 包含與排除

    Example: 僅包含指定用戶 ID
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles  |
        | USER-01 | alice    | Alice   | author |
        | USER-02 | bob      | Bob     | author |
        | USER-03 | charlie  | Charlie | author |
      When 用戶 "Admin" 查詢用戶列表，include 為 ["USER-01", "USER-03"]
      Then 操作成功
      And 查詢結果應包含 2 位用戶

    Example: 排除指定用戶 ID
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles  |
        | USER-01 | alice    | Alice   | author |
        | USER-02 | bob      | Bob     | author |
        | USER-03 | charlie  | Charlie | author |
      When 用戶 "Admin" 查詢用戶列表，exclude 為 ["USER-02"]
      Then 操作成功
      And 查詢結果應包含 2 位用戶

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依名稱升序排列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles  |
        | USER-01 | alice    | Charlie | author |
        | USER-02 | bob      | Alice   | author |
        | USER-03 | charlie  | Bob     | author |
      When 用戶 "Admin" 查詢用戶列表，排序為 "name" 順序為 "asc"
      Then 操作成功
      And 第 1 位用戶的名稱應為 "Alice"
      And 第 2 位用戶的名稱應為 "Bob"
      And 第 3 位用戶的名稱應為 "Charlie"

    Example: 依 ID 降序排列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
        | USER-02 | bob      | Bob   | author |
        | USER-03 | charlie  | Charlie | author |
      When 用戶 "Admin" 查詢用戶列表，排序為 "id" 順序為 "desc"
      Then 操作成功
      And 第 1 位用戶的名稱應為 "Charlie"
      And 第 2 位用戶的名稱應為 "Bob"
      And 第 3 位用戶的名稱應為 "Alice"

    Example: 依 registered_date 排序
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | registered_date       | roles  |
        | USER-01 | alice    | Alice   | 2026-01-01T10:00:00   | author |
        | USER-02 | bob      | Bob     | 2026-01-03T10:00:00   | author |
        | USER-03 | charlie  | Charlie | 2026-01-02T10:00:00   | author |
      When 用戶 "Admin" 查詢用戶列表，排序為 "registered_date" 順序為 "asc"
      Then 操作成功
      And 第 1 位用戶的名稱應為 "Alice"
      And 第 2 位用戶的名稱應為 "Charlie"
      And 第 3 位用戶的名稱應為 "Bob"

    Example: 依 slug 排序
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | slug    | roles  |
        | USER-01 | alice    | Alice   | c-user  | author |
        | USER-02 | bob      | Bob     | a-user  | author |
        | USER-03 | charlie  | Charlie | b-user  | author |
      When 用戶 "Admin" 查詢用戶列表，排序為 "slug" 順序為 "asc"
      Then 操作成功
      And 第 1 位用戶的名稱應為 "Bob"
      And 第 2 位用戶的名稱應為 "Charlie"
      And 第 3 位用戶的名稱應為 "Alice"

    Example: 依 include 陣列順序排列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles  |
        | USER-01 | alice    | Alice   | author |
        | USER-02 | bob      | Bob     | author |
        | USER-03 | charlie  | Charlie | author |
      When 用戶 "Admin" 查詢用戶列表，include 為 ["USER-03", "USER-01", "USER-02"]，排序為 "include"
      Then 操作成功
      And 第 1 位用戶的名稱應為 "Charlie"
      And 第 2 位用戶的名稱應為 "Alice"
      And 第 3 位用戶的名稱應為 "Bob"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 前置（context）- edit context 需認證且有 list_users 能力

    Example: 未認證用戶無法使用 edit context 查詢列表
      When 未認證用戶查詢用戶列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 非 Administrator 無法使用 edit context 查詢列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢用戶列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Administrator 可使用 edit context 查詢列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | email          | roles  |
        | USER-01 | alice    | Alice | alice@test.com | author |
      When 用戶 "Admin" 查詢用戶列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 位用戶應包含欄位 "email"
      And 查詢結果中第 1 位用戶應包含欄位 "roles"
      And 查詢結果中第 1 位用戶應包含欄位 "username"
      And 查詢結果中第 1 位用戶應包含欄位 "registered_date"
      And 查詢結果中第 1 位用戶應包含欄位 "capabilities"
