
Feature: 取得導航修訂版本
  作為導航編輯者
  我想要取得特定的導航修訂版本
  以便查看導航在某個時間點的內容

  # 參考: https://developer.wordpress.org/rest-api/reference/navigation-revisions/#retrieve-a-navigation-revision

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法取得導航修訂版本
      Given 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 未認證用戶取得導航 "NAV-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需具備父導航的編輯權限（Editor 以上）

    Example: Editor 可取得導航的修訂版本
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | content                      | date                |
        | REV-001 | Alice  | Main Nav v1 | <!-- wp:navigation-link /--># | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 取得導航 "NAV-001" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Main Nav v1"
      And 查詢結果應包含欄位 "parent" 為 "NAV-001"

    Example: Administrator 可取得任何導航的修訂版本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得導航 "NAV-001" 的修訂版本 "REV-001"
      Then 操作成功

    Example: Author 無法取得導航修訂版本
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 取得導航 "NAV-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得導航修訂版本
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 用戶 "Bob" 取得導航 "NAV-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法取得導航修訂版本
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 用戶 "Eve" 取得導航 "NAV-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 父導航與修訂版本必須存在

    Example: 父導航不存在回傳 404
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 取得導航 "NONEXIST" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

    Example: 修訂版本不存在回傳 404
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 取得導航 "NAV-001" 的修訂版本 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

    Example: 修訂版本不屬於指定的父導航回傳 404
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title      | status  |
        | NAV-001 | Alice  | Nav One    | PUBLISH |
        | NAV-002 | Alice  | Nav Two    | PUBLISH |
      And 導航 "NAV-002" 有以下修訂版本：
        | id      | author | title        | date                |
        | REV-001 | Alice  | Nav Two v1   | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 取得導航 "NAV-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ==========================================================
  # Context 支援
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: 預設 view context 回傳 rendered 欄位
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | content                      | date                |
        | REV-001 | Alice  | Main Nav v1 | <!-- wp:navigation-link /--># | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 取得導航 "NAV-001" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Main Nav v1"
      And 查詢結果應包含欄位 "content" rendered 不為空

    Example: edit context 回傳含 raw 欄位
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | content                      | date                |
        | REV-001 | Alice  | Main Nav v1 | <!-- wp:navigation-link /--># | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 取得導航 "NAV-001" 的修訂版本 "REV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果中 title 應包含 raw 欄位
      And 查詢結果中 content 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | date                |
        | REV-001 | Alice  | Main Nav v1 | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 取得導航 "NAV-001" 的修訂版本 "REV-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "slug"

  # ==========================================================
  # 回應欄位完整性
  # ==========================================================

  Rule: 後置（欄位）- 回應包含完整的導航修訂版本欄位

    Example: 取得導航修訂版本回傳完整欄位
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 導航 "NAV-001" 有以下修訂版本：
        | id      | author | title       | content                      | date                |
        | REV-001 | Alice  | Main Nav v1 | <!-- wp:navigation-link /--># | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 取得導航 "NAV-001" 的修訂版本 "REV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "modified"
      And 查詢結果應包含欄位 "modified_gmt"
      And 查詢結果應包含欄位 "parent" 為 "NAV-001"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "guid"
