Feature: 範本列表
  作為系統管理員
  我想要查詢所有範本
  以便管理網站的區塊範本配置

  # 參考: https://developer.wordpress.org/rest-api/reference/templates/#list-templates

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法查詢範本列表
      When 未認證用戶查詢範本列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢範本列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢範本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢範本列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢範本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢範本列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢範本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢範本列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢範本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有範本

    Example: Administrator 查詢範本列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                              | slug       | theme            | type        | source | status  |
        | twentytwentyfive//index         | index      | twentytwentyfive | wp_template | theme  | publish |
        | twentytwentyfive//single        | single     | twentytwentyfive | wp_template | theme  | publish |
        | twentytwentyfive//archive       | archive    | twentytwentyfive | wp_template | theme  | publish |
      When 用戶 "Admin" 查詢範本列表
      Then 操作成功
      And 查詢結果應包含 3 個範本

  # ==========================================================
  # 回應欄位
  # ==========================================================

  Rule: 後置（欄位）- 回應包含範本完整資訊

    Example: 範本列表包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                          | slug  | theme            | type        | source | origin | title      | description     | status  | wp_id | has_theme_file | author | is_custom | modified            |
        | twentytwentyfive//index     | index | twentytwentyfive | wp_template | theme  | theme  | Index      | Main template   | publish | 101   | true           | 0      | false     | 2026-01-15T10:00:00 |
      When 用戶 "Admin" 查詢範本列表
      Then 操作成功
      And 第 1 個範本應包含欄位 "id" 為 "twentytwentyfive//index"
      And 第 1 個範本應包含欄位 "slug" 為 "index"
      And 第 1 個範本應包含欄位 "theme" 為 "twentytwentyfive"
      And 第 1 個範本應包含欄位 "type" 為 "wp_template"
      And 第 1 個範本應包含欄位 "source" 為 "theme"
      And 第 1 個範本應包含欄位 "origin" 為 "theme"
      And 第 1 個範本應包含欄位 "content" 不為空
      And 第 1 個範本應包含欄位 "title" 不為空
      And 第 1 個範本應包含欄位 "description" 為 "Main template"
      And 第 1 個範本應包含欄位 "status" 為 "publish"
      And 第 1 個範本應包含欄位 "wp_id" 為 101
      And 第 1 個範本應包含欄位 "has_theme_file" 為 true
      And 第 1 個範本應包含欄位 "is_custom" 為 false
      And 第 1 個範本應包含欄位 "modified" 不為空

  # ==========================================================
  # 依 wp_id 篩選
  # ==========================================================

  Rule: 後置（wp_id 篩選）- 支援依 wp_id 篩選範本

    Example: 依 wp_id 篩選範本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                          | slug   | wp_id |
        | twentytwentyfive//index     | index  | 101   |
        | twentytwentyfive//single    | single | 102   |
      When 用戶 "Admin" 查詢範本列表，wp_id 為 101
      Then 操作成功
      And 查詢結果應包含 1 個範本
      And 第 1 個範本應包含欄位 "slug" 為 "index"

  # ==========================================================
  # 依 area 篩選
  # ==========================================================

  Rule: 後置（area 篩選）- 支援依 area 篩選範本

    Example: 依 area 篩選範本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                          | slug   | area          |
        | twentytwentyfive//header    | header | header        |
        | twentytwentyfive//footer    | footer | footer        |
        | twentytwentyfive//index     | index  | uncategorized |
      When 用戶 "Admin" 查詢範本列表，area 為 "header"
      Then 操作成功
      And 查詢結果應包含 1 個範本
      And 第 1 個範本應包含欄位 "slug" 為 "header"

  # ==========================================================
  # 依 post_type 篩選
  # ==========================================================

  Rule: 後置（post_type 篩選）- 支援依 post_type 篩選範本

    Example: 依 post_type 篩選範本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                          | slug   | post_type |
        | twentytwentyfive//single    | single | post      |
        | twentytwentyfive//page      | page   | page      |
        | twentytwentyfive//index     | index  | post      |
      When 用戶 "Admin" 查詢範本列表，post_type 為 "page"
      Then 操作成功
      And 查詢結果應包含 1 個範本

  # ==========================================================
  # Context
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: edit context 包含 raw 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title |
        | twentytwentyfive//index | index | Index |
      When 用戶 "Admin" 查詢範本列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個範本的 title 應包含 raw 欄位
      And 查詢結果中第 1 個範本的 content 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title |
        | twentytwentyfive//index | index | Index |
      When 用戶 "Admin" 查詢範本列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 個範本應包含欄位 "id"
      And 查詢結果中第 1 個範本應包含欄位 "slug"
      And 查詢結果中第 1 個範本應包含欄位 "theme"
      And 查詢結果中第 1 個範本應包含欄位 "type"

  # ==========================================================
  # 空結果
  # ==========================================================

  Rule: 後置（空結果）- 無範本時返回空陣列

    Example: 篩選條件無符合範本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | area          |
        | twentytwentyfive//index | index | uncategorized |
      When 用戶 "Admin" 查詢範本列表，area 為 "nonexistent"
      Then 操作成功
      And 查詢結果應包含 0 個範本
