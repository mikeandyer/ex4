Feature: 取得頁面
  作為用戶
  我想要透過 ID 取得單一頁面
  以便閱讀頁面內容

  # 參考: https://developer.wordpress.org/rest-api/reference/pages/#retrieve-a-page

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得已發布頁面

    Example: 任何人可查看已發布頁面（無需認證）
      Given 系統中有以下頁面：
        | id       | author | title       | status  | menu_order | comment_status | ping_status |
        | PAGE-001 | Alice  | Public Page | PUBLISH | 0          | open           | open        |
      When 未認證用戶查詢頁面 "PAGE-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Public Page"
      And 查詢結果應包含欄位 "type" 為 "page"
      And 查詢結果應包含欄位 "menu_order" 為 0
      And 查詢結果應包含欄位 "parent" 為 0
      And 查詢結果應包含欄位 "link" 不為空
      And 查詢結果應包含欄位 "guid" 不為空

    Example: 已認證用戶可查看已發布頁面
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下頁面：
        | id       | author | title       | status  |
        | PAGE-001 | Alice  | Public Page | PUBLISH |
      When 用戶 "Bob" 查詢頁面 "PAGE-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Public Page"

  Rule: 前置（存在性）- 頁面不存在回傳 404

    Example: 查詢不存在的頁面
      When 未認證用戶查詢頁面 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳 rendered 欄位，隱藏 raw

    Example: view context 不包含 raw 欄位
      Given 系統中有以下頁面：
        | id       | author | title       | content          | status  |
        | PAGE-001 | Alice  | Public Page | <p>Hello</p>     | PUBLISH |
      When 未認證用戶查詢頁面 "PAGE-001"，context 為 "view"
      Then 操作成功
      And 查詢結果的 title 應包含 rendered 欄位
      And 查詢結果的 title 不應包含 raw 欄位
      And 查詢結果的 content 應包含 rendered 欄位
      And 查詢結果的 content 不應包含 raw 欄位
      And 查詢結果不應包含欄位 "password"

  Rule: 後置（context）- edit context 回傳所有欄位含 raw

    Example: edit context 包含 raw 和敏感欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title   | content    | status |
        | PAGE-001 | Alice  | My Page | Raw content | DRAFT  |
      When 用戶 "Alice" 查詢頁面 "PAGE-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 title 應包含 raw 欄位
      And 查詢結果的 content 應包含 raw 欄位
      And 查詢結果應包含欄位 "generated_slug"
      And 查詢結果應包含欄位 "permalink_template"

  Rule: 前置（context）- edit context 需認證且有編輯權限

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下頁面：
        | id       | author | title       | status  |
        | PAGE-001 | Alice  | Public Page | PUBLISH |
      When 未認證用戶查詢頁面 "PAGE-001"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 非作者的 Author 無法使用 edit context 查看他人頁面
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title       | status  |
        | PAGE-001 | Alice  | Alice Page  | PUBLISH |
      When 用戶 "Bob" 查詢頁面 "PAGE-001"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 系統中有以下頁面：
        | id       | author | title       | status  |
        | PAGE-001 | Alice  | Public Page | PUBLISH |
      When 未認證用戶查詢頁面 "PAGE-001"，context 為 "embed"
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
  # Draft / Pending 頁面權限
  # ==========================================================

  Rule: 前置（權限）- Draft 頁面僅作者本人或 Editor 以上可查看

    Example: 作者可查看自己的 draft 頁面
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title      | status |
        | PAGE-002 | Alice  | Draft Page | DRAFT  |
      When 用戶 "Alice" 查詢頁面 "PAGE-002"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Draft Page"

    Example: Editor 可查看他人的 draft 頁面
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title      | status |
        | PAGE-002 | Alice  | Draft Page | DRAFT  |
      When 用戶 "Charlie" 查詢頁面 "PAGE-002"
      Then 操作成功

    Example: 其他 Author 無法查看他人的 draft 頁面
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title      | status |
        | PAGE-002 | Alice  | Draft Page | DRAFT  |
      When 用戶 "Bob" 查詢頁面 "PAGE-002"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

    Example: 未認證用戶無法查看 draft 頁面
      Given 系統中有以下頁面：
        | id       | author | title      | status |
        | PAGE-002 | Alice  | Draft Page | DRAFT  |
      When 未認證用戶查詢頁面 "PAGE-002"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  # ==========================================================
  # Private 頁面權限
  # ==========================================================

  Rule: 前置（權限）- Private 頁面僅 Editor 以上可查看

    Example: Editor 可查看 private 頁面
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title        | status  |
        | PAGE-003 | Alice  | Private Page | PRIVATE |
      When 用戶 "Charlie" 查詢頁面 "PAGE-003"
      Then 操作成功

    Example: 作者本人無法查看自己的 private 頁面（僅 Editor 以上）
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title        | status  |
        | PAGE-003 | Alice  | Private Page | PRIVATE |
      When 用戶 "Alice" 查詢頁面 "PAGE-003"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  # ==========================================================
  # Trash 頁面權限
  # ==========================================================

  Rule: 前置（權限）- Trash 頁面僅作者本人或 Editor 以上可查看

    Example: 作者可查看自己的 trash 頁面
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title        | status |
        | PAGE-004 | Alice  | Trashed Page | TRASH  |
      When 用戶 "Alice" 查詢頁面 "PAGE-004"
      Then 操作成功

    Example: 其他用戶無法查看他人的 trash 頁面
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title        | status |
        | PAGE-004 | Alice  | Trashed Page | TRASH  |
      When 用戶 "Bob" 查詢頁面 "PAGE-004"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  # ==========================================================
  # 密碼保護頁面
  # ==========================================================

  Rule: 前置（密碼）- 密碼保護頁面需提供正確密碼

    Example: 提供正確密碼可查看密碼保護頁面
      Given 系統中有以下密碼保護頁面：
        | id       | author | title          | status  | password  |
        | PAGE-005 | Alice  | Protected Page | PUBLISH | secret123 |
      When 未認證用戶查詢頁面 "PAGE-005"，密碼為 "secret123"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Protected Page"
      And 查詢結果的 content 的 protected 應為 true

    Example: 密碼錯誤無法查看密碼保護頁面的內容
      Given 系統中有以下密碼保護頁面：
        | id       | author | title          | status  | password  |
        | PAGE-005 | Alice  | Protected Page | PUBLISH | secret123 |
      When 未認證用戶查詢頁面 "PAGE-005"，密碼為 "wrong"
      Then 操作失敗
      And 錯誤訊息應為 "incorrect password"

    Example: 未提供密碼無法查看密碼保護頁面的內容
      Given 系統中有以下密碼保護頁面：
        | id       | author | title          | status  | password  |
        | PAGE-005 | Alice  | Protected Page | PUBLISH | secret123 |
      When 未認證用戶查詢頁面 "PAGE-005"
      Then 操作失敗
      And 錯誤訊息應為 "password required"

    Example: 作者無需密碼即可查看自己的密碼保護頁面
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下密碼保護頁面：
        | id       | author | title          | status  | password  |
        | PAGE-005 | Alice  | Protected Page | PUBLISH | secret123 |
      When 用戶 "Alice" 查詢頁面 "PAGE-005"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Protected Page"

  # ==========================================================
  # 父頁面階層回應
  # ==========================================================

  Rule: 後置（階層）- 回應中包含 parent 欄位

    Example: 子頁面回應包含父頁面 ID
      Given 系統中有以下頁面：
        | id       | author | title       | parent   | status  |
        | PAGE-001 | Alice  | Parent Page |          | PUBLISH |
        | PAGE-002 | Alice  | Child Page  | PAGE-001 | PUBLISH |
      When 未認證用戶查詢頁面 "PAGE-002"
      Then 操作成功
      And 查詢結果應包含欄位 "parent" 為 "PAGE-001"

    Example: 頂層頁面的 parent 為 0
      Given 系統中有以下頁面：
        | id       | author | title      | status  |
        | PAGE-001 | Alice  | Top Level  | PUBLISH |
      When 未認證用戶查詢頁面 "PAGE-001"
      Then 操作成功
      And 查詢結果應包含欄位 "parent" 為 0

  # ==========================================================
  # 選單排序回應
  # ==========================================================

  Rule: 後置（選單排序）- 回應中包含 menu_order 欄位

    Example: 頁面正確回傳 menu_order
      Given 系統中有以下頁面：
        | id       | author | title      | menu_order | status  |
        | PAGE-001 | Alice  | First Page | 5          | PUBLISH |
      When 未認證用戶查詢頁面 "PAGE-001"
      Then 操作成功
      And 查詢結果應包含欄位 "menu_order" 為 5

  # ==========================================================
  # 模板回應
  # ==========================================================

  Rule: 後置（模板）- 回應中包含 template 欄位

    Example: 頁面正確回傳 template
      Given 系統中有以下頁面：
        | id       | author | title           | template   | status  |
        | PAGE-001 | Alice  | Full Width Page | full-width | PUBLISH |
      When 未認證用戶查詢頁面 "PAGE-001"
      Then 操作成功
      And 查詢結果應包含欄位 "template" 為 "full-width"
