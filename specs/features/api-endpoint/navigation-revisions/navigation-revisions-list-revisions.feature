
Feature: 導航修訂版本列表
  作為導航編輯者
  我想要查詢導航的修訂版本列表
  以便追蹤導航選單的歷史變更記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/navigation-revisions/#list-navigation-revisions

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢導航修訂版本列表
      Given 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 未認證用戶查詢導航 "NAV-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需具備父導航的編輯權限（Editor 以上）

    Example: Editor 可查詢導航的修訂版本列表
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | Main Nav v2 | 2026-01-02T10:00:00 |
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本

    Example: Administrator 可查詢導航的修訂版本列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 查詢導航 "NAV-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 1 筆修訂版本

    Example: Author 無法查詢導航修訂版本列表
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Charlie" 查詢導航 "NAV-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢導航修訂版本列表
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Bob" 查詢導航 "NAV-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法查詢導航修訂版本列表
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Eve" 查詢導航 "NAV-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父導航存在性
  # ==========================================================

  Rule: 前置（存在性）- 父導航必須存在

    Example: 查詢不存在導航的修訂版本列表回傳 404
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 查詢導航 "NONEXIST" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設依日期降序排列

    Example: 導航修訂版本列表預設依日期降序排列
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | Main Nav v2 | 2026-01-02T10:00:00 |
        | REV-003 | Alice  | Main Nav v3 | 2026-01-03T10:00:00 |
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 3 筆修訂版本
      And 第 1 筆修訂版本的標題應為 "Main Nav v3"
      And 第 2 筆修訂版本的標題應為 "Main Nav v2"
      And 第 3 筆修訂版本的標題應為 "Main Nav v1"

    Example: 無修訂版本時回傳空列表
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 0 筆修訂版本

  # ==========================================================
  # 分頁 (page, per_page, offset)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有 15 筆修訂版本
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有 15 筆修訂版本
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本

    Example: 預設每頁 10 筆
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有 15 筆修訂版本
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本

    Example: 使用 offset 跳過前 N 筆
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有 15 筆修訂版本
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表，offset 為 5，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本

    Example: per_page 最大值為 100
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依日期升序排列
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | Main Nav v2 | 2026-01-02T10:00:00 |
        | REV-003 | Alice  | Main Nav v3 | 2026-01-03T10:00:00 |
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表，排序為 "date" 順序為 "asc"
      Then 操作成功
      And 第 1 筆修訂版本的標題應為 "Main Nav v1"
      And 第 2 筆修訂版本的標題應為 "Main Nav v2"
      And 第 3 筆修訂版本的標題應為 "Main Nav v3"

    Example: 依 ID 排序
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title  | date                |
        | REV-003 | Alice  | Third  | 2026-01-03T10:00:00 |
        | REV-001 | Alice  | First  | 2026-01-01T10:00:00 |
        | REV-002 | Alice  | Second | 2026-01-02T10:00:00 |
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 筆修訂版本的標題應為 "First"
      And 第 2 筆修訂版本的標題應為 "Second"
      And 第 3 筆修訂版本的標題應為 "Third"

  # ==========================================================
  # Context
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: 使用 edit context 查詢導航修訂版本列表
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 筆修訂版本的 title 應包含 raw 欄位

    Example: 使用 embed context 查詢導航修訂版本列表
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 查詢導航 "NAV-001" 的修訂版本列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 筆修訂版本應包含欄位 "id"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "author"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "date"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "parent"
