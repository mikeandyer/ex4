
Feature: 取得導航
  作為用戶
  我想要取得特定的導航詳細資訊
  以便查看導航選單的內容與設定

  # 參考: https://developer.wordpress.org/rest-api/reference/navigations/#retrieve-a-navigation

  # ==========================================================
  # 公開存取
  # ==========================================================

  Rule: 後置（公開）- 未認證用戶可查看已發布的導航

    Example: 未認證用戶可取得已發布的導航
      Given 系統中有以下導航：
        | id      | author | title    | content                            | status  |
        | NAV-001 | Alice  | Main Nav | <!-- wp:navigation-link /-->       | PUBLISH |
      When 未認證用戶取得導航 "NAV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "NAV-001"
      And 查詢結果應包含欄位 "title" rendered 為 "Main Nav"
      And 查詢結果應包含欄位 "type" 為 "wp_navigation"
      And 查詢結果應包含欄位 "status" 為 "publish"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（權限）- 非公開導航需認證與權限

    Example: 未認證用戶無法取得 draft 導航
      Given 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Draft Nav | DRAFT  |
      When 未認證用戶取得導航 "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 未認證用戶無法取得 private 導航
      Given 系統中有以下導航：
        | id      | author | title       | status  |
        | NAV-001 | Alice  | Private Nav | PRIVATE |
      When 未認證用戶取得導航 "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可取得他人的 draft 導航
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Draft Nav | DRAFT  |
      When 用戶 "Charlie" 取得導航 "NAV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "draft"

    Example: Administrator 可取得任何導航
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導航：
        | id      | author | title       | status  |
        | NAV-001 | Alice  | Private Nav | PRIVATE |
      When 用戶 "Admin" 取得導航 "NAV-001"
      Then 操作成功

    Example: Subscriber 無法取得 draft 導航
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Draft Nav | DRAFT  |
      When 用戶 "Eve" 取得導航 "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 導航必須存在

    Example: 取得不存在的導航回傳 404
      When 未認證用戶取得導航 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  # ==========================================================
  # Context 支援
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: 預設 view context 回傳 rendered 欄位
      Given 系統中有以下導航：
        | id      | author | title    | content                      | status  |
        | NAV-001 | Alice  | Main Nav | <!-- wp:navigation-link /--># | PUBLISH |
      When 未認證用戶取得導航 "NAV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Main Nav"
      And 查詢結果應包含欄位 "content" rendered 不為空

    Example: edit context 回傳含 raw 欄位
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | content                      | status  |
        | NAV-001 | Alice  | Main Nav | <!-- wp:navigation-link /--># | PUBLISH |
      When 用戶 "Charlie" 取得導航 "NAV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果中 title 應包含 raw 欄位
      And 查詢結果中 content 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 未認證用戶取得導航 "NAV-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "slug"

  # ==========================================================
  # 回應欄位完整性
  # ==========================================================

  Rule: 後置（欄位）- 回應包含完整的導航欄位

    Example: 取得導航回傳完整欄位
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | content                      | status  | date                |
        | NAV-001 | Alice  | Main Nav | <!-- wp:navigation-link /--># | PUBLISH | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 取得導航 "NAV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "NAV-001"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "content"
      And 查詢結果應包含欄位 "status" 為 "publish"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "modified"
      And 查詢結果應包含欄位 "modified_gmt"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "type" 為 "wp_navigation"
      And 查詢結果應包含欄位 "guid"
