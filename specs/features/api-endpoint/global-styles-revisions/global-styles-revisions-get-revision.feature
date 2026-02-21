Feature: 取得單一全域樣式修訂版本
  作為 Administrator
  我想要取得全域樣式的單一修訂版本
  以便查看特定時間點的全域樣式快照

  # 參考: https://developer.wordpress.org/rest-api/reference/global-styles-revisions/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法取得全域樣式修訂版本
      Given 系統中有全域樣式，ID 為 "GS-001"
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 未認證用戶取得全域樣式 "GS-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 僅 Administrator 可取得全域樣式修訂版本

    Example: Subscriber 無法取得全域樣式修訂版本
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有全域樣式，ID 為 "GS-001"
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Eve" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得全域樣式修訂版本
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Dave" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得全域樣式修訂版本
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Alice" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得全域樣式修訂版本
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Charlie" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # Administrator 取得修訂版本
  # ==========================================================

  Rule: 後置（查詢）- Administrator 可取得完整修訂版本資訊

    Example: Administrator 成功取得單一修訂版本
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "styles"
      And 查詢結果應包含欄位 "settings"

    Example: 修訂版本的 parent 指向父全域樣式
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果的 parent 應為 "GS-001"

    Example: 修訂版本包含 styles 與 settings 快照
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果的 styles 不為空
      And 查詢結果的 settings 不為空

  # ==========================================================
  # 不存在的資源
  # ==========================================================

  Rule: 前置（存在性）- 修訂版本與父全域樣式必須存在

    Example: 取得不存在的修訂版本回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      When 用戶 "Admin" 取得全域樣式 "GS-001" 的修訂版本 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

    Example: 取得不存在全域樣式的修訂版本回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得全域樣式 "NONEXIST" 的修訂版本 "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 後置（context）- 支援 context 參數控制回應格式

    Example: edit context 包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "styles"
      And 查詢結果應包含欄位 "settings"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 取得全域樣式 "GS-001" 的修訂版本 "REV-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
