Feature: 取得範本修訂版本
  作為系統管理員
  我想要取得特定的範本修訂版本
  以便查看範本在某個時間點的內容

  # 參考: https://developer.wordpress.org/rest-api/reference/template-revisions/#retrieve-a-template-revision

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法取得範本修訂版本
      Given 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 未認證用戶取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得範本修訂版本
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Frank" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得範本修訂版本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得範本修訂版本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可取得範本修訂版本

    Example: 取得範本修訂版本的完整資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | content              | date                |
        | REV-001 | Index v1 | <!-- wp:heading -->  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "parent" 為 "twentytwentyfive//index"
      And 查詢結果應包含欄位 "title" rendered 為 "Index v1"
      And 查詢結果應包含欄位 "content" rendered 不為空
      And 查詢結果應包含欄位 "date" 不為空
      And 查詢結果應包含欄位 "author" 不為空

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 父範本與修訂版本必須存在

    Example: 父範本不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得範本 "twentytwentyfive//nonexistent" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

    Example: 修訂版本不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Admin" 取得範本 "twentytwentyfive//index" 的修訂版本 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

    Example: 修訂版本不屬於指定的父範本回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                       | slug   | title  | status  |
        | twentytwentyfive//index  | index  | Index  | publish |
        | twentytwentyfive//single | single | Single | publish |
      And 範本 "twentytwentyfive//single" 有以下修訂版本：
        | id      | title     | date                |
        | REV-001 | Single v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ==========================================================
  # Context 支援
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: view context 回傳 rendered 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | content              | date                |
        | REV-001 | Index v1 | <!-- wp:heading -->  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Index v1"
      And 查詢結果應包含欄位 "content" rendered 不為空

    Example: edit context 回傳含 raw 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | content              | date                |
        | REV-001 | Index v1 | <!-- wp:heading -->  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果中 title 應包含 raw 欄位
      And 查詢結果中 content 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "parent"

  # ==========================================================
  # 回應欄位完整性
  # ==========================================================

  Rule: 後置（欄位）- 回應包含完整的修訂版本欄位

    Example: 取得修訂版本回傳完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | content              | date                |
        | REV-001 | Index v1 | <!-- wp:heading -->  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "modified"
      And 查詢結果應包含欄位 "modified_gmt"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "guid"
