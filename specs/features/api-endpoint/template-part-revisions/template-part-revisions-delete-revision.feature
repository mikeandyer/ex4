Feature: 刪除模板組件修訂版本
  作為系統管理員
  我想要刪除模板組件的修訂版本
  以便清理不需要的歷史記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/template-part-revisions/#delete-a-template-part-revision

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力（Administrator）

    Example: 未認證用戶無法刪除模板組件修訂版本
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
      When 未認證用戶刪除模板組件 "flavor-developer//header" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法刪除模板組件修訂版本
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
      When 用戶 "Frank" 刪除模板組件 "flavor-developer//header" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法刪除模板組件修訂版本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 刪除模板組件 "flavor-developer//header" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 父模板組件與修訂版本必須存在

    Example: 父模板組件不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//nonexist" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

    Example: 修訂版本不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//header" 的修訂版本 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

    Example: 修訂版本不屬於指定的父模板組件回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
        | flavor-developer//footer | footer | flavor-developer | footer | PUBLISH |
      And 模板組件 "flavor-developer//footer" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Footer v1  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//header" 的修訂版本 "REV-001"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ==========================================================
  # force=true 必要性
  # ==========================================================

  Rule: 前置（參數）- 必須帶 force=true 參數

    Example: 不帶 force 參數無法刪除模板組件修訂版本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//header" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

  # ==========================================================
  # 永久刪除行為
  # ==========================================================

  Rule: 後置（永久刪除）- 修訂版本永久從資料庫中移除

    Example: 刪除模板組件修訂版本後從系統中移除
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
        | REV-002 | Admin  | Header v2  | 2026-01-02T10:00:00 |
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//header" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 系統中應不存在修訂版本 "REV-001"
      And 模板組件 "flavor-developer//header" 的修訂版本數量應為 1

  # ==========================================================
  # 刪除不影響父模板組件
  # ==========================================================

  Rule: 後置（隔離）- 刪除修訂版本不影響父模板組件

    Example: 刪除修訂版本後父模板組件仍然存在
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 刪除模板組件 "flavor-developer//header" 的修訂版本 "REV-001"，force 為 true
      Then 操作成功
      And 模板組件 "flavor-developer//header" 應仍然存在
      And 模板組件 "flavor-developer//header" 的狀態應為 "PUBLISH"
