Feature: 取得文章
  作為用戶
  我想要透過 ID 取得單一文章
  以便閱讀文章內容

  # 參考: https://developer.wordpress.org/rest-api/reference/posts/#retrieve-a-post

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得已發布文章

    Example: 任何人可查看已發布文章（無需認證）
      Given 系統中有以下文章：
        | id       | author | title       | status  | format   | sticky | comment_status | ping_status |
        | POST-001 | Alice  | Public Post | PUBLISH | standard | false  | open           | open        |
      When 未認證用戶查詢文章 "POST-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Public Post"
      And 查詢結果應包含欄位 "type" 為 "post"
      And 查詢結果應包含欄位 "format" 為 "standard"
      And 查詢結果應包含欄位 "sticky" 為 false
      And 查詢結果應包含欄位 "link" 不為空
      And 查詢結果應包含欄位 "guid" 不為空

    Example: 已認證用戶可查看已發布文章
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | Public Post | PUBLISH |
      When 用戶 "Bob" 查詢文章 "POST-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Public Post"

  Rule: 前置（存在性）- 文章不存在回傳 404

    Example: 查詢不存在的文章
      When 未認證用戶查詢文章 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳 rendered 欄位，隱藏 raw

    Example: view context 不包含 raw 欄位
      Given 系統中有以下文章：
        | id       | author | title       | content          | status  |
        | POST-001 | Alice  | Public Post | <p>Hello</p>     | PUBLISH |
      When 未認證用戶查詢文章 "POST-001"，context 為 "view"
      Then 操作成功
      And 查詢結果的 title 應包含 rendered 欄位
      And 查詢結果的 title 不應包含 raw 欄位
      And 查詢結果的 content 應包含 rendered 欄位
      And 查詢結果的 content 不應包含 raw 欄位
      And 查詢結果不應包含欄位 "password"

  Rule: 後置（context）- edit context 回傳所有欄位含 raw

    Example: edit context 包含 raw 和敏感欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title       | content    | status |
        | POST-001 | Alice  | My Post     | Raw content | DRAFT  |
      When 用戶 "Alice" 查詢文章 "POST-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 title 應包含 raw 欄位
      And 查詢結果的 content 應包含 raw 欄位
      And 查詢結果應包含欄位 "generated_slug"
      And 查詢結果應包含欄位 "permalink_template"

  Rule: 前置（context）- edit context 需認證且有編輯權限

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | Public Post | PUBLISH |
      When 未認證用戶查詢文章 "POST-001"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 非作者的 Author 無法使用 edit context 查看他人文章
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | Alice Post  | PUBLISH |
      When 用戶 "Bob" 查詢文章 "POST-001"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | Public Post | PUBLISH |
      When 未認證用戶查詢文章 "POST-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "type"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "excerpt"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "featured_media"
      And 查詢結果不應包含欄位 "content"
      And 查詢結果不應包含欄位 "comment_status"

  # ==========================================================
  # Draft / Pending 文章權限
  # ==========================================================

  Rule: 前置（權限）- Draft 文章僅作者本人或 Editor 以上可查看

    Example: 作者可查看自己的 draft 文章
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title      | status |
        | POST-002 | Alice  | Draft Post | DRAFT  |
      When 用戶 "Alice" 查詢文章 "POST-002"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Draft Post"

    Example: Editor 可查看他人的 draft 文章
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title      | status |
        | POST-002 | Alice  | Draft Post | DRAFT  |
      When 用戶 "Charlie" 查詢文章 "POST-002"
      Then 操作成功

    Example: 其他 Author 無法查看他人的 draft 文章
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title      | status |
        | POST-002 | Alice  | Draft Post | DRAFT  |
      When 用戶 "Bob" 查詢文章 "POST-002"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

    Example: 未認證用戶無法查看 draft 文章
      Given 系統中有以下文章：
        | id       | author | title      | status |
        | POST-002 | Alice  | Draft Post | DRAFT  |
      When 未認證用戶查詢文章 "POST-002"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # Private 文章權限
  # ==========================================================

  Rule: 前置（權限）- Private 文章僅 Editor 以上可查看

    Example: Editor 可查看 private 文章
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-003 | Alice  | Private Post | PRIVATE |
      When 用戶 "Charlie" 查詢文章 "POST-003"
      Then 操作成功

    Example: 作者本人無法查看自己的 private 文章（僅 Editor 以上）
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-003 | Alice  | Private Post | PRIVATE |
      When 用戶 "Alice" 查詢文章 "POST-003"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # Trash 文章權限
  # ==========================================================

  Rule: 前置（權限）- Trash 文章僅作者本人或 Editor 以上可查看

    Example: 作者可查看自己的 trash 文章
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title        | status |
        | POST-004 | Alice  | Trashed Post | TRASH  |
      When 用戶 "Alice" 查詢文章 "POST-004"
      Then 操作成功

    Example: 其他用戶無法查看他人的 trash 文章
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title        | status |
        | POST-004 | Alice  | Trashed Post | TRASH  |
      When 用戶 "Bob" 查詢文章 "POST-004"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # 密碼保護文章
  # ==========================================================

  Rule: 前置（密碼）- 密碼保護文章需提供正確密碼

    Example: 提供正確密碼可查看密碼保護文章
      Given 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-005 | Alice  | Protected Post | PUBLISH | secret123 |
      When 未認證用戶查詢文章 "POST-005"，密碼為 "secret123"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Protected Post"
      And 查詢結果的 content 的 protected 應為 true

    Example: 密碼錯誤無法查看密碼保護文章的內容
      Given 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-005 | Alice  | Protected Post | PUBLISH | secret123 |
      When 未認證用戶查詢文章 "POST-005"，密碼為 "wrong"
      Then 操作失敗
      And 錯誤訊息應為 "incorrect password"

    Example: 未提供密碼無法查看密碼保護文章的內容
      Given 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-005 | Alice  | Protected Post | PUBLISH | secret123 |
      When 未認證用戶查詢文章 "POST-005"
      Then 操作失敗
      And 錯誤訊息應為 "password required"

    Example: 作者無需密碼即可查看自己的密碼保護文章
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下密碼保護文章：
        | id       | author | title          | status  | password  |
        | POST-005 | Alice  | Protected Post | PUBLISH | secret123 |
      When 用戶 "Alice" 查詢文章 "POST-005"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Protected Post"

  # ==========================================================
  # 分類與標籤回應
  # ==========================================================

  Rule: 後置（分類法）- 回應中包含 categories 和 tags 陣列

    Example: 文章回應包含關聯的分類和標籤
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-006 | Alice  | Tech Post | PUBLISH |
      And 文章 "POST-006" 關聯分類 "CAT-01"
      And 文章 "POST-006" 關聯標籤 "TAG-01"
      When 未認證用戶查詢文章 "POST-006"
      Then 操作成功
      And 文章的 categories 應包含 "CAT-01"
      And 文章的 tags 應包含 "TAG-01"

  # ==========================================================
  # 文章格式回應
  # ==========================================================

  Rule: 後置（格式）- 回應中包含文章格式

    Example: gallery 格式文章正確回傳格式
      Given 系統中有以下文章：
        | id       | author | title      | status  | format  |
        | POST-007 | Alice  | My Gallery | PUBLISH | gallery |
      When 未認證用戶查詢文章 "POST-007"
      Then 操作成功
      And 查詢結果應包含欄位 "format" 為 "gallery"

  # ==========================================================
  # 置頂文章回應
  # ==========================================================

  Rule: 後置（sticky）- 回應中包含置頂狀態

    Example: 置頂文章正確回傳 sticky 狀態
      Given 系統中有以下文章：
        | id       | author | title       | status  | sticky |
        | POST-008 | Alice  | Sticky Post | PUBLISH | true   |
      When 未認證用戶查詢文章 "POST-008"
      Then 操作成功
      And 查詢結果應包含欄位 "sticky" 為 true
