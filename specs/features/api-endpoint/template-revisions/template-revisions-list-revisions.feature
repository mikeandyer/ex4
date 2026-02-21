Feature: 範本修訂版本列表
  作為系統管理員
  我想要查詢範本的修訂版本列表
  以便追蹤範本的歷史變更記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/template-revisions/#list-template-revisions

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法查詢範本修訂版本列表
      Given 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 未認證用戶查詢範本 "twentytwentyfive//index" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢範本修訂版本列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Frank" 查詢範本 "twentytwentyfive//index" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢範本修訂版本列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Charlie" 查詢範本 "twentytwentyfive//index" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢範本修訂版本列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Alice" 查詢範本 "twentytwentyfive//index" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢範本修訂版本列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Dave" 查詢範本 "twentytwentyfive//index" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父範本存在性
  # ==========================================================

  Rule: 前置（存在性）- 父範本必須存在

    Example: 查詢不存在範本的修訂版本列表回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//nonexistent" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設依日期降序排列

    Example: Administrator 查詢範本修訂版本列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
        | REV-002 | Index v2 | 2026-01-02T10:00:00 |
        | REV-003 | Index v3 | 2026-01-03T10:00:00 |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 3 筆修訂版本
      And 第 1 筆修訂版本的標題應為 "Index v3"
      And 第 2 筆修訂版本的標題應為 "Index v2"
      And 第 3 筆修訂版本的標題應為 "Index v1"

    Example: 無修訂版本時回傳空列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 0 筆修訂版本

  # ==========================================================
  # 分頁
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 預設每頁 10 筆
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有 15 筆修訂版本
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 2

    Example: 指定每頁筆數
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有 15 筆修訂版本
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index" 的修訂版本列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有 15 筆修訂版本
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index" 的修訂版本列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本

    Example: per_page 最大值為 100
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index" 的修訂版本列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # Context
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: edit context 包含 raw 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index" 的修訂版本列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 筆修訂版本的 title 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index" 的修訂版本列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 筆修訂版本應包含欄位 "id"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "author"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "date"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "parent"
