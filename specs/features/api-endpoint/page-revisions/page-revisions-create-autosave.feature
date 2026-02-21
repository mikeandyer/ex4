Feature: 建立頁面自動儲存
  作為頁面作者或編輯
  我想要為頁面建立自動儲存
  以便在編輯過程中暫存變更而不影響已發布的內容

  # 參考: https://developer.wordpress.org/rest-api/reference/page-revisions/#create-a-page-revision-autosave

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立頁面自動儲存
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 未認證用戶為頁面 "PAGE-001" 建立自動儲存，標題為 "Updated Title"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 需具備父頁面的編輯權限

    Example: Author 可為自己的頁面建立自動儲存
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Alice" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Updated Title"
      Then 操作成功

    Example: Editor 可為他人的頁面建立自動儲存
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Charlie" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Editor Updated"
      Then 操作成功

    Example: Administrator 可為任何頁面建立自動儲存
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Admin" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Admin Updated"
      Then 操作成功

    Example: Author 無法為他人的頁面建立自動儲存
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Bob" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Bob Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立頁面自動儲存
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Dave" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Dave Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立頁面自動儲存
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Eve" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Eve Updated"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父頁面存在性
  # ==========================================================

  Rule: 前置（存在性）- 父頁面必須存在

    Example: 父頁面不存在時無法建立自動儲存
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 為頁面 "NONEXIST" 建立自動儲存，標題為 "Updated Title"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  # ==========================================================
  # 建立自動儲存 — 各欄位
  # ==========================================================

  Rule: 後置（標題）- 可儲存修改後的標題

    Example: 建立自動儲存包含修改後的標題
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title    | status  |
        | PAGE-001 | Alice  | Original | PUBLISH |
      When 用戶 "Alice" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Updated Title"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Updated Title"
      And 查詢結果應包含欄位 "parent" 為 "PAGE-001"

  Rule: 後置（內容）- 可儲存修改後的內容

    Example: 建立自動儲存包含修改後的內容
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title   | content          | status  |
        | PAGE-001 | Alice  | My Page | Original content | PUBLISH |
      When 用戶 "Alice" 為頁面 "PAGE-001" 建立自動儲存，content 為 "Updated content here"
      Then 操作成功
      And 查詢結果應包含欄位 "content" rendered 不為空

  Rule: 後置（摘要）- 可儲存修改後的摘要

    Example: 建立自動儲存包含修改後的摘要
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title   | excerpt          | status  |
        | PAGE-001 | Alice  | My Page | Original excerpt | PUBLISH |
      When 用戶 "Alice" 為頁面 "PAGE-001" 建立自動儲存，excerpt 為 "Updated excerpt"
      Then 操作成功

  Rule: 後置（完整欄位）- 可同時儲存多個欄位

    Example: 建立自動儲存包含標題、內容和摘要
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title    | content  | excerpt  | status  |
        | PAGE-001 | Alice  | Original | Old text | Old intro| PUBLISH |
      When 用戶 "Alice" 為頁面 "PAGE-001" 建立自動儲存：
        | title         | content         | excerpt         |
        | New Title     | New content     | New excerpt     |
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "New Title"

  # ==========================================================
  # 覆蓋行為
  # ==========================================================

  Rule: 後置（覆蓋）- 新的自動儲存覆蓋先前的自動儲存

    Example: 同一用戶的新自動儲存覆蓋舊自動儲存
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      And 用戶 "Alice" 已為頁面 "PAGE-001" 建立自動儲存，標題為 "First Save"
      When 用戶 "Alice" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Second Save"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Second Save"

  # ==========================================================
  # 不影響父頁面
  # ==========================================================

  Rule: 後置（隔離）- 自動儲存不影響父頁面的已發布內容

    Example: 自動儲存後父頁面標題不變
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title          | status  |
        | PAGE-001 | Alice  | Original Title | PUBLISH |
      When 用戶 "Alice" 為頁面 "PAGE-001" 建立自動儲存，標題為 "Autosave Title"
      Then 操作成功
      And 頁面 "PAGE-001" 的標題應仍為 "Original Title"
