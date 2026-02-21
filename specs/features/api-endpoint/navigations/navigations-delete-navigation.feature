
Feature: 刪除導航
  作為導航編輯者
  我想要刪除導航選單
  以便移除不需要的導航結構

  # 參考: https://developer.wordpress.org/rest-api/reference/navigations/#delete-a-navigation

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除導航
      Given 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 未認證用戶刪除導航 "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需具備 edit_theme_options 能力（Editor 以上）

    Example: Editor 可刪除導航
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 刪除導航 "NAV-001"
      Then 操作成功

    Example: Administrator 可刪除導航
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Admin" 刪除導航 "NAV-001"
      Then 操作成功

    Example: Author 無法刪除導航
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Charlie" 刪除導航 "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除導航
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Bob" 刪除導航 "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除導航
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Eve" 刪除導航 "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 導航必須存在

    Example: 刪除不存在的導航回傳 404
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 刪除導航 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  # ==========================================================
  # 移至回收桶（預設行為）
  # ==========================================================

  Rule: 後置（回收桶）- 預設刪除移至回收桶

    Example: 刪除導航預設移至回收桶
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 刪除導航 "NAV-001"
      Then 操作成功
      And 導航 "NAV-001" 的狀態應為 "TRASH"

    Example: 刪除後回傳導航資訊（含 TRASH 狀態）
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 刪除導航 "NAV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除

    Example: 永久刪除導航
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status |
        | NAV-001 | Alice  | Main Nav | TRASH  |
      When 用戶 "Dave" 永久刪除導航 "NAV-001"
      Then 操作成功
      And 系統中應不存在導航 "NAV-001"

    Example: 可永久刪除非 trash 狀態的導航
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 永久刪除導航 "NAV-001"
      Then 操作成功
      And 系統中應不存在導航 "NAV-001"

  # ==========================================================
  # 從回收桶還原
  # ==========================================================

  Rule: 後置（還原）- 可從回收桶還原導航

    Example: 從回收桶還原導航
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title      | status |
        | NAV-001 | Alice  | Trashed Nav | TRASH  |
      When 用戶 "Dave" 還原導航 "NAV-001"
      Then 操作成功
      And 導航 "NAV-001" 的狀態應為 "DRAFT"

  Rule: 前置（狀態）- 非 trash 狀態的導航無法還原

    Example: 非 trash 導航無法還原
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 還原導航 "NAV-001"
      Then 操作失敗
      And 錯誤訊息應為 "navigation is not in trash"
