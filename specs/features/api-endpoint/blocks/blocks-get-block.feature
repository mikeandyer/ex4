Feature: 取得區塊
  作為編輯以上角色的用戶
  我想要透過 ID 取得單一可重複使用區塊
  以便查看或編輯區塊內容

  # 參考: https://developer.wordpress.org/rest-api/reference/blocks/#retrieve-a-block

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得已發布區塊

    Example: Editor 可查看已發布區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title       | status  |
        | BLK-001 | Charlie | CTA Button  | PUBLISH |
      When 用戶 "Charlie" 查詢區塊 "BLK-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "CTA Button"
      And 查詢結果應包含欄位 "type" 為 "wp_block"
      And 查詢結果應包含欄位 "link" 不為空
      And 查詢結果應包含欄位 "guid" 不為空

    Example: Administrator 可查看已發布區塊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊：
        | id      | author | title       | status  |
        | BLK-001 | Admin  | Hero Banner | PUBLISH |
      When 用戶 "Admin" 查詢區塊 "BLK-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Hero Banner"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 查詢區塊需認證且為 Editor 以上

    Example: 未認證用戶無法查詢區塊
      Given 系統中有以下區塊：
        | id      | author  | title       | status  |
        | BLK-001 | Charlie | CTA Button  | PUBLISH |
      When 未認證用戶查詢區塊 "BLK-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢區塊
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下區塊：
        | id      | author  | title       | status  |
        | BLK-001 | Charlie | CTA Button  | PUBLISH |
      When 用戶 "Frank" 查詢區塊 "BLK-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id      | author  | title       | status  |
        | BLK-001 | Charlie | CTA Button  | PUBLISH |
      When 用戶 "Alice" 查詢區塊 "BLK-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 區塊不存在回傳 404

    Example: 查詢不存在的區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢區塊 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳 rendered 欄位，隱藏 raw

    Example: view context 不包含 raw 欄位
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title      | content                     | status  |
        | BLK-001 | Charlie | CTA Button | <!-- wp:paragraph -->test   | PUBLISH |
      When 用戶 "Charlie" 查詢區塊 "BLK-001"，context 為 "view"
      Then 操作成功
      And 查詢結果的 title 應包含 rendered 欄位
      And 查詢結果的 title 不應包含 raw 欄位
      And 查詢結果的 content 應包含 rendered 欄位
      And 查詢結果的 content 不應包含 raw 欄位
      And 查詢結果不應包含欄位 "password"

  Rule: 後置（context）- edit context 回傳所有欄位含 raw

    Example: edit context 包含 raw 和敏感欄位
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title      | content      | status |
        | BLK-001 | Charlie | CTA Button | Raw content  | DRAFT  |
      When 用戶 "Charlie" 查詢區塊 "BLK-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 title 應包含 raw 欄位
      And 查詢結果的 content 應包含 raw 欄位

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | CTA Button | PUBLISH |
      When 用戶 "Charlie" 查詢區塊 "BLK-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "type"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "title"
      And 查詢結果不應包含欄位 "content"

  # ==========================================================
  # 非發布狀態區塊
  # ==========================================================

  Rule: 後置（權限）- Editor 可查看所有狀態的區塊

    Example: Editor 可查看 draft 區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title       | status |
        | BLK-002 | Charlie | Draft Block | DRAFT  |
      When 用戶 "Charlie" 查詢區塊 "BLK-002"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Draft Block"

    Example: Editor 可查看 private 區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title         | status  |
        | BLK-003 | Charlie | Private Block | PRIVATE |
      When 用戶 "Charlie" 查詢區塊 "BLK-003"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Private Block"

    Example: Editor 可查看 pending 區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title         | status  |
        | BLK-004 | Charlie | Pending Block | PENDING |
      When 用戶 "Charlie" 查詢區塊 "BLK-004"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Pending Block"

    Example: Editor 可查看 trash 區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊：
        | id      | author  | title         | status |
        | BLK-005 | Charlie | Trashed Block | TRASH  |
      When 用戶 "Charlie" 查詢區塊 "BLK-005"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

  # ==========================================================
  # 密碼保護區塊
  # ==========================================================

  Rule: 前置（密碼）- 密碼保護區塊需提供正確密碼或為 Editor+

    Example: Editor 無需密碼即可查看密碼保護區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下密碼保護區塊：
        | id      | author  | title           | status  | password  |
        | BLK-006 | Charlie | Protected Block | PUBLISH | secret123 |
      When 用戶 "Charlie" 查詢區塊 "BLK-006"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Protected Block"

    Example: 提供正確密碼可查看密碼保護區塊
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下密碼保護區塊：
        | id      | author  | title           | status  | password  |
        | BLK-006 | Charlie | Protected Block | PUBLISH | secret123 |
      When 用戶 "Charlie" 查詢區塊 "BLK-006"，密碼為 "secret123"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Protected Block"
      And 查詢結果的 content 的 protected 應為 true
