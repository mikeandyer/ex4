
Feature: 建立導航自動儲存
  作為導航編輯者
  我想要為導航建立自動儲存
  以便在編輯過程中暫存變更而不影響已發布的導航內容

  # 參考: https://developer.wordpress.org/rest-api/reference/navigation-revisions/#create-a-navigation-revision-autosave

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立導航自動儲存
      Given 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 未認證用戶為導航 "NAV-001" 建立自動儲存，標題為 "Updated Nav"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需具備父導航的編輯權限（Editor 以上）

    Example: Editor 可為導航建立自動儲存
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Dave" 為導航 "NAV-001" 建立自動儲存，標題為 "Updated Nav"
      Then 操作成功

    Example: Administrator 可為任何導航建立自動儲存
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Admin" 為導航 "NAV-001" 建立自動儲存，標題為 "Admin Updated"
      Then 操作成功

    Example: Author 無法建立導航自動儲存
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Charlie" 為導航 "NAV-001" 建立自動儲存，標題為 "Charlie Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立導航自動儲存
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Bob" 為導航 "NAV-001" 建立自動儲存，標題為 "Bob Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立導航自動儲存
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      When 用戶 "Eve" 為導航 "NAV-001" 建立自動儲存，標題為 "Eve Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父導航存在性
  # ==========================================================

  Rule: 前置（存在性）- 父導航必須存在

    Example: 父導航不存在時無法建立自動儲存
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 為導航 "NONEXIST" 建立自動儲存，標題為 "Updated Nav"
      Then 操作失敗
      And 錯誤訊息應為 "navigation not found"

  # ==========================================================
  # 建立自動儲存 — 各欄位
  # ==========================================================

  Rule: 後置（標題）- 可儲存修改後的標題

    Example: 建立自動儲存包含修改後的標題
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Original | PUBLISH |
      When 用戶 "Dave" 為導航 "NAV-001" 建立自動儲存，標題為 "Updated Title"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Updated Title"
      And 查詢結果應包含欄位 "parent" 為 "NAV-001"

  Rule: 後置（內容）- 可儲存修改後的導航內容

    Example: 建立自動儲存包含修改後的導航內容
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | content                      | status  |
        | NAV-001 | Alice  | Main Nav | <!-- wp:navigation-link /--># | PUBLISH |
      When 用戶 "Dave" 為導航 "NAV-001" 建立自動儲存，content 為 "<!-- wp:navigation-link {\"label\":\"Home\",\"url\":\"/\"} /-->"
      Then 操作成功
      And 查詢結果應包含欄位 "content" rendered 不為空

  Rule: 後置（完整欄位）- 可同時儲存標題和內容

    Example: 建立自動儲存包含標題和內容
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | content                      | status  |
        | NAV-001 | Alice  | Original | <!-- wp:navigation-link /--># | PUBLISH |
      When 用戶 "Dave" 為導航 "NAV-001" 建立自動儲存：
        | title       | content                                                    |
        | New Title   | <!-- wp:navigation-link {"label":"About","url":"/about"} /--> |
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "New Title"

  # ==========================================================
  # 覆蓋行為
  # ==========================================================

  Rule: 後置（覆蓋）- 新的自動儲存覆蓋先前的自動儲存

    Example: 同一用戶的新自動儲存覆蓋舊自動儲存
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title    | status  |
        | NAV-001 | Alice  | Main Nav | PUBLISH |
      And 用戶 "Dave" 已為導航 "NAV-001" 建立自動儲存，標題為 "First Save"
      When 用戶 "Dave" 為導航 "NAV-001" 建立自動儲存，標題為 "Second Save"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Second Save"

  # ==========================================================
  # 不影響父導航
  # ==========================================================

  Rule: 後置（隔離）- 自動儲存不影響父導航的已發布內容

    Example: 自動儲存後父導航標題不變
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中有以下導航：
        | id      | author | title          | status  |
        | NAV-001 | Alice  | Original Title | PUBLISH |
      When 用戶 "Dave" 為導航 "NAV-001" 建立自動儲存，標題為 "Autosave Title"
      Then 操作成功
      And 導航 "NAV-001" 的標題應仍為 "Original Title"
