Feature: 刪除範本修訂版本
  作為系統管理員
  我想要刪除範本的修訂版本
  以便清理不需要的歷史記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/template-revisions/#delete-a-template-revision

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法刪除範本修訂版本
      Given 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 未認證用戶刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法刪除範本修訂版本
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Frank" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法刪除範本修訂版本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除範本修訂版本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除範本修訂版本
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 父範本與修訂版本必須存在

    Example: 父範本不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//nonexistent" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

    Example: 修訂版本不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//index" 的修訂版本 "NONEXIST"，force 為 true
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
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ==========================================================
  # force=true 必要性
  # ==========================================================

  Rule: 前置（參數）- 必須帶 force=true 參數

    Example: 不帶 force 參數無法刪除修訂版本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

    Example: force=false 時無法刪除修訂版本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 false
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

  # ==========================================================
  # 永久刪除行為
  # ==========================================================

  Rule: 後置（永久刪除）- 修訂版本永久從資料庫中移除

    Example: 刪除修訂版本後從系統中移除
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
        | REV-002 | Index v2 | 2026-01-02T10:00:00 |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 系統中應不存在修訂版本 "REV-001"
      And 範本 "twentytwentyfive//index" 的修訂版本數量應為 1

    Example: 刪除修訂版本回傳被刪除的修訂版本資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "parent"

  # ==========================================================
  # 刪除不影響父範本
  # ==========================================================

  Rule: 後置（隔離）- 刪除修訂版本不影響父範本

    Example: 刪除修訂版本後父範本仍然存在
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下範本：
        | id                      | slug  | title | status  |
        | twentytwentyfive//index | index | Index | publish |
      And 範本 "twentytwentyfive//index" 有以下修訂版本：
        | id      | title    | date                |
        | REV-001 | Index v1 | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除範本 "twentytwentyfive//index" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      When 用戶 "Admin" 查詢範本 "twentytwentyfive//index"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "publish"
