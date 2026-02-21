
Feature: 更新導航
  作為導航編輯者
  我想要更新導航的標題、內容、狀態或其他屬性
  以便修正或改善導航選單結構

  # 參考: https://developer.wordpress.org/rest-api/reference/navigations/#update-a-navigation

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新導航
      Given 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Old Title | DRAFT  |
      When 未認證用戶更新導航 "NAV-001"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需具備 edit_theme_options 能力（Editor 以上）

    Example: Editor 可更新導航
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Dave" 更新導航 "NAV-001"，標題為 "New Title"
      Then 操作成功
      And 導航 "NAV-001" 的 title rendered 應為 "New Title"

    Example: Administrator 可更新導航
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Admin" 更新導航 "NAV-001"，標題為 "Admin Changed"
      Then 操作成功
      And 導航 "NAV-001" 的 title rendered 應為 "Admin Changed"

    Example: Author 無法更新導航
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Charlie" 更新導航 "NAV-001"，標題為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新導航
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Bob" 更新導航 "NAV-001"，標題為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新導航
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Eve" 更新導航 "NAV-001"，標題為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 導航必須存在

    Example: 更新不存在的導航回傳 404
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 更新導航 "NONEXIST"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新導航標題
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title     | status |
        | NAV-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Dave" 更新導航 "NAV-001"，標題為 "New Title"
      Then 操作成功
      And 導航 "NAV-001" 的 title rendered 應為 "New Title"

    Example: 更新導航內容
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | content                      | status |
        | NAV-001 | Alice  | Main Nav | <!-- wp:navigation-link /--># | DRAFT  |
      When 用戶 "Dave" 更新導航 "NAV-001"：
        | content                                                    |
        | <!-- wp:navigation-link {"label":"Home","url":"/"} /-->   |
      Then 操作成功
      And 導航 "NAV-001" 的 content rendered 不為空

    Example: 更新導航 slug
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | slug     | status |
        | NAV-001 | Alice  | Main Nav | main-nav | DRAFT  |
      When 用戶 "Dave" 更新導航 "NAV-001"：
        | slug       |
        | new-slug   |
      Then 操作成功
      And 導航 "NAV-001" 的 slug 應為 "new-slug"

  # ==========================================================
  # 狀態變更
  # ==========================================================

  Rule: 後置（狀態）- Editor 可變更導航狀態

    Example: Editor 將 draft 導航發布
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status |
        | NAV-001 | Alice  | Main Nav | DRAFT  |
      When 用戶 "Dave" 更新導航 "NAV-001"：
        | status  |
        | publish |
      Then 操作成功
      And 導航 "NAV-001" 的狀態應為 "PUBLISH"

    Example: Editor 將導航設為 private
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 更新導航 "NAV-001"：
        | status  |
        | private |
      Then 操作成功
      And 導航 "NAV-001" 的狀態應為 "PRIVATE"

  # ==========================================================
  # modified 自動更新
  # ==========================================================

  Rule: 後置（時間戳）- modified 自動更新

    Example: 更新導航後 modified 應改變
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status |
        | NAV-001 | Alice  | Main Nav | DRAFT  |
      When 用戶 "Dave" 更新導航 "NAV-001"，標題為 "Updated Nav"
      Then 操作成功
      And 導航 "NAV-001" 的 modified 應晚於建立時間
