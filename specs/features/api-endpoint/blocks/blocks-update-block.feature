Feature: 更新區塊
  作為編輯以上角色的用戶
  我想要更新可重複使用區塊的標題、內容或狀態
  以便修正或改善區塊

  # 參考: https://developer.wordpress.org/rest-api/reference/blocks/#update-a-block

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新區塊
      Given 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | Old Title  | DRAFT  |
      When 未認證用戶更新區塊 "BLK-001"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Editor 以上可更新區塊

    Example: Subscriber 無法更新區塊
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | Old Title  | DRAFT  |
      When 用戶 "Frank" 更新區塊 "BLK-001"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | Old Title  | DRAFT  |
      When 用戶 "Alice" 更新區塊 "BLK-001"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新區塊
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | Old Title  | DRAFT  |
      When 用戶 "Dave" 更新區塊 "BLK-001"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 區塊必須存在

    Example: 更新不存在的區塊回傳 404
      When 用戶 "Charlie" 更新區塊 "NONEXIST"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新區塊標題
      Given 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | Old Title  | DRAFT  |
      When 用戶 "Charlie" 更新區塊 "BLK-001"，標題為 "New Title"
      Then 操作成功
      And 區塊 "BLK-001" 的 title rendered 應為 "New Title"

    Example: 更新區塊內容
      Given 系統中有以下區塊：
        | id      | author  | title      | content     | status |
        | BLK-001 | Charlie | CTA Button | Old content | DRAFT  |
      When 用戶 "Charlie" 更新區塊 "BLK-001"：
        | content                                                       |
        | <!-- wp:paragraph --><p>New content</p><!-- /wp:paragraph --> |
      Then 操作成功
      And 區塊 "BLK-001" 的 content raw 應為 "<!-- wp:paragraph --><p>New content</p><!-- /wp:paragraph -->"

    Example: 更新區塊 slug
      Given 系統中有以下區塊：
        | id      | author  | title      | slug       | status |
        | BLK-001 | Charlie | CTA Button | cta-button | DRAFT  |
      When 用戶 "Charlie" 更新區塊 "BLK-001"：
        | slug       |
        | new-cta    |
      Then 操作成功
      And 區塊 "BLK-001" 的 slug 應為 "new-cta"

  # ==========================================================
  # 狀態變更
  # ==========================================================

  Rule: 後置（狀態）- Editor 可變更區塊狀態

    Example: 將 draft 區塊發布
      Given 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | My Block   | DRAFT  |
      When 用戶 "Charlie" 更新區塊 "BLK-001"：
        | status  |
        | publish |
      Then 操作成功
      And 區塊 "BLK-001" 的狀態應為 "PUBLISH"
      And 區塊 "BLK-001" 的 date 不為空

    Example: 將區塊設為 private
      Given 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Charlie" 更新區塊 "BLK-001"：
        | status  |
        | private |
      Then 操作成功
      And 區塊 "BLK-001" 的狀態應為 "PRIVATE"

    Example: 將 publish 區塊改回 draft
      Given 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Charlie" 更新區塊 "BLK-001"：
        | status |
        | draft  |
      Then 操作成功
      And 區塊 "BLK-001" 的狀態應為 "DRAFT"

  # ==========================================================
  # 密碼保護
  # ==========================================================

  Rule: 後置（密碼）- 可新增或移除密碼保護

    Example: 為區塊設定密碼保護
      Given 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Charlie" 更新區塊 "BLK-001"：
        | password    |
        | newpassword |
      Then 操作成功
      And 區塊 "BLK-001" 的 content 的 protected 應為 true

    Example: 移除密碼保護（傳入空字串）
      Given 系統中有以下密碼保護區塊：
        | id      | author  | title      | status  | password |
        | BLK-001 | Charlie | My Block   | PUBLISH | secret   |
      When 用戶 "Charlie" 更新區塊 "BLK-001"：
        | password |
        |          |
      Then 操作成功
      And 區塊 "BLK-001" 的 content 的 protected 應為 false

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新區塊的 meta
      Given 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | My Block   | DRAFT  |
      When 用戶 "Charlie" 更新區塊 "BLK-001"，meta 為 {"sync_status": "modified"}
      Then 操作成功
      And 區塊 "BLK-001" 的 meta 應包含 "sync_status" 為 "modified"

  # ==========================================================
  # modified 自動更新
  # ==========================================================

  Rule: 後置（時間戳）- modified 自動更新

    Example: 更新區塊後 modified 應改變
      Given 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | My Block   | DRAFT  |
      When 用戶 "Charlie" 更新區塊 "BLK-001"，標題為 "Updated Block"
      Then 操作成功
      And 區塊 "BLK-001" 的 modified 應晚於建立時間

  # ==========================================================
  # Administrator 操作
  # ==========================================================

  Rule: 後置（管理員）- Administrator 可更新任何區塊

    Example: Administrator 可更新 Editor 建立的區塊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | Old Title  | DRAFT  |
      When 用戶 "Admin" 更新區塊 "BLK-001"，標題為 "Admin Changed"
      Then 操作成功
      And 區塊 "BLK-001" 的 title rendered 應為 "Admin Changed"
