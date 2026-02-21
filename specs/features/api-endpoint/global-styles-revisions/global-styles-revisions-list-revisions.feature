Feature: 全域樣式修訂版本列表
  作為 Administrator
  我想要查詢全域樣式的修訂版本列表
  以便追蹤全域樣式的歷史變更記錄

  # 參考: https://developer.wordpress.org/rest-api/reference/global-styles-revisions/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法查詢全域樣式修訂版本列表
      Given 系統中有全域樣式，ID 為 "GS-001"
      When 未認證用戶查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 僅 Administrator 可查詢全域樣式修訂版本

    Example: Subscriber 無法查詢全域樣式修訂版本列表
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Eve" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢全域樣式修訂版本列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Dave" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢全域樣式修訂版本列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Alice" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢全域樣式修訂版本列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Charlie" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設依日期降序排列

    Example: Administrator 查詢全域樣式修訂版本列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
        | REV-002 | Admin  | 2026-01-02T10:00:00 |
        | REV-003 | Admin  | 2026-01-03T10:00:00 |
      When 用戶 "Admin" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 3 筆修訂版本
      And 第 1 筆修訂版本的日期應晚於第 2 筆修訂版本
      And 第 2 筆修訂版本的日期應晚於第 3 筆修訂版本

    Example: 查詢結果包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果中第 1 筆修訂版本應包含欄位 "id"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "author"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "date"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "parent"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "styles"
      And 查詢結果中第 1 筆修訂版本應包含欄位 "settings"

    Example: 無修訂版本時回傳空列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      When 用戶 "Admin" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 0 筆修訂版本

  # ==========================================================
  # 父全域樣式存在性
  # ==========================================================

  Rule: 前置（存在性）- 父全域樣式必須存在

    Example: 查詢不存在全域樣式的修訂版本列表回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢全域樣式 "NONEXIST" 的修訂版本列表
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  # ==========================================================
  # 分頁 (page, per_page)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有 15 筆修訂版本
      When 用戶 "Admin" 查詢全域樣式 "GS-001" 的修訂版本列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有 15 筆修訂版本
      When 用戶 "Admin" 查詢全域樣式 "GS-001" 的修訂版本列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本

    Example: 預設每頁 10 筆
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有 15 筆修訂版本
      When 用戶 "Admin" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本

  # ==========================================================
  # 修訂版本的 styles 與 settings
  # ==========================================================

  Rule: 後置（內容）- 每筆修訂版本包含當時的 styles 與 settings 快照

    Example: 修訂版本包含 styles 與 settings 快照
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      And 全域樣式 "GS-001" 有以下修訂版本：
        | id      | author | date                |
        | REV-001 | Admin  | 2026-01-01T10:00:00 |
      When 用戶 "Admin" 查詢全域樣式 "GS-001" 的修訂版本列表
      Then 操作成功
      And 查詢結果中第 1 筆修訂版本的 styles 不為空
      And 查詢結果中第 1 筆修訂版本的 settings 不為空
