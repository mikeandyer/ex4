Feature: 取得模板組件修訂版本
  作為系統管理員
  我想要取得特定的模板組件修訂版本
  以便查看模板組件在某個時間點的內容

  # 參考: https://developer.wordpress.org/rest-api/reference/template-part-revisions/#retrieve-a-template-part-revision

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力（Administrator）

    Example: 未認證用戶無法取得模板組件修訂版本
      Given 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
      When 未認證用戶取得模板組件 "flavor-developer//header" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法取得模板組件修訂版本
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
      When 用戶 "Frank" 取得模板組件 "flavor-developer//header" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得模板組件修訂版本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | date                |
        | REV-001 | Admin  | Header v1  | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 取得模板組件 "flavor-developer//header" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（權限）- Administrator 可取得任何模板組件修訂版本

    Example: Administrator 可取得模板組件修訂版本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | content                    | date                |
        | REV-001 | Admin  | Header v1  | <!-- wp:paragraph -->test  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Header v1"
      And 查詢結果應包含欄位 "parent"

  # ==========================================================
  # 存在性驗證
  # ==========================================================

  Rule: 前置（存在性）- 父模板組件與修訂版本必須存在

    Example: 父模板組件不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得模板組件 "flavor-developer//nonexist" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

    Example: 修訂版本不存在回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header" 的修訂版本 "NONEXIST"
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
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ==========================================================
  # Context 支援
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: 預設 view context 回傳 rendered 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | content                    | date                |
        | REV-001 | Admin  | Header v1  | <!-- wp:paragraph -->test  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Header v1"
      And 查詢結果應包含欄位 "content" rendered 不為空

    Example: edit context 回傳含 raw 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | content                    | date                |
        | REV-001 | Admin  | Header v1  | <!-- wp:paragraph -->test  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header" 的修訂版本 "REV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果中 title 應包含 raw 欄位
      And 查詢結果中 content 應包含 raw 欄位

    Example: edit context 回傳含修訂版本完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下模板組件：
        | id                       | slug   | theme       | area   | status  |
        | flavor-developer//header | header | flavor-developer | header | PUBLISH |
      And 模板組件 "flavor-developer//header" 有以下修訂版本：
        | id      | author | title      | content                    | date                |
        | REV-001 | Admin  | Header v1  | <!-- wp:paragraph -->test  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得模板組件 "flavor-developer//header" 的修訂版本 "REV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "REV-001"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果中 title 應包含 raw 欄位
      And 查詢結果中 content 應包含 raw 欄位
