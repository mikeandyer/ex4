Feature: 區塊修訂版本列表
  作為區塊作者或編輯
  我想要查詢區塊的修訂版本列表
  以便追蹤可重複使用區塊的歷史變更記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/block-revisions/#list-block-revisions

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢區塊修訂版本列表
      Given 系統中有以下區塊：
        | id        | author | title     | status  |
        | BLOCK-001 | Alice  | My Block  | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | My Block v1  | 2026-01-01T10:00:00 |
      When 未認證用戶查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需具備父區塊的編輯權限

    Example: Author 可查詢自己區塊的修訂版本列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | My Block v1  | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | My Block v2  | 2026-01-02T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本

    Example: Editor 可查詢他人區塊的修訂版本列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | My Block v1  | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 1 筆修訂版本

    Example: Author 無法查詢他人區塊的修訂版本列表
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      When 用戶 "Bob" 查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢區塊修訂版本列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      When 用戶 "Dave" 查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢區塊修訂版本列表
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      When 用戶 "Eve" 查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父區塊存在性
  # ==========================================================

  Rule: 前置（存在性）- 父區塊必須存在

    Example: 查詢不存在區塊的修訂版本列表回傳 404
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢區塊 "NONEXIST" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設依日期降序排列

    Example: 區塊修訂版本列表預設依日期降序排列
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | My Block v1  | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | My Block v2  | 2026-01-02T10:00:00 |
        | REV-003 | Alice  | My Block v3  | 2026-01-03T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 3 筆修訂版本
      And 第 1 筆修訂版本的標題應為 "My Block v3"
      And 第 2 筆修訂版本的標題應為 "My Block v2"
      And 第 3 筆修訂版本的標題應為 "My Block v1"

    Example: 無修訂版本時回傳空列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 0 筆修訂版本

  # ==========================================================
  # 分頁 (page, per_page, offset)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有 15 筆修訂版本
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有 15 筆修訂版本
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本

    Example: 預設每頁 10 筆
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有 15 筆修訂版本
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本

    Example: 使用 offset 跳過前 N 筆
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有 15 筆修訂版本
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，offset 為 5，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本

    Example: per_page 最大值為 100
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依日期升序排列
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | My Block v1  | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | My Block v2  | 2026-01-02T10:00:00 |
        | REV-003 | Alice  | My Block v3  | 2026-01-03T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，排序為 "date" 順序為 "asc"
      Then 操作成功
      And 第 1 筆修訂版本的標題應為 "My Block v1"
      And 第 2 筆修訂版本的標題應為 "My Block v2"
      And 第 3 筆修訂版本的標題應為 "My Block v3"

    Example: 依 ID 排序
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title    | date                |
        | REV-003 | Alice  | Third    | 2026-01-03T10:00:00 |
        | REV-001 | Alice  | First    | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | Second   | 2026-01-02T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 筆修訂版本的標題應為 "First"
      And 第 2 筆修訂版本的標題應為 "Second"
      And 第 3 筆修訂版本的標題應為 "Third"

    Example: 依 slug 排序
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title    | slug       | date                |
        | REV-001 | Alice  | C Rev    | c-revision | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | A Rev    | a-revision | 2026-01-02T10:00:00 |
        | REV-003 | Alice  | B Rev    | b-revision | 2026-01-03T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，排序為 "slug" 順序為 "asc"
      Then 操作成功
      And 第 1 筆修訂版本的標題應為 "A Rev"
      And 第 2 筆修訂版本的標題應為 "B Rev"
      And 第 3 筆修訂版本的標題應為 "C Rev"

  # ==========================================================
  # Include / Exclude
  # ==========================================================

  Rule: 後置（篩選）- 支援依修訂版本 ID 包含與排除

    Example: 僅包含指定修訂版本 ID
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title    | date                |
        | REV-001 | Alice  | Rev 1    | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | Rev 2    | 2026-01-02T10:00:00 |
        | REV-003 | Alice  | Rev 3    | 2026-01-03T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，include 為 ["REV-001", "REV-003"]
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本

    Example: 排除指定修訂版本 ID
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title    | date                |
        | REV-001 | Alice  | Rev 1    | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | Rev 2    | 2026-01-02T10:00:00 |
        | REV-003 | Alice  | Rev 3    | 2026-01-03T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，exclude 為 ["REV-002"]
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援搜尋修訂版本

    Example: 依關鍵字搜尋區塊修訂版本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title             | date                |
        | REV-001 | Alice  | Initial Layout    | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | Major Redesign    | 2026-01-02T10:00:00 |
        | REV-003 | Alice  | Final Layout      | 2026-01-03T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，搜尋 "Layout"
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本

  # ==========================================================
  # Context
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: 使用 edit context 查詢區塊修訂版本列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | My Block v1  | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 筆修訂版本的 title 應包含 raw 欄位

    Example: 使用 embed context 查詢區塊修訂版本列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id        | author | title    | status  |
        | BLOCK-001 | Alice  | My Block | PUBLISH |
      And 區塊 "BLOCK-001" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | My Block v1  | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 查詢區塊 "BLOCK-001" 的修訂版本列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 筆修訂版本應包含欄位 "id"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "author"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "date"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "parent"
