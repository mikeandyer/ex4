Feature: 更新頁面
  作為頁面作者或編輯
  我想要更新頁面的標題、內容、狀態或其他屬性
  以便修正或改善頁面

  # 參考: https://developer.wordpress.org/rest-api/reference/pages/#update-a-page

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新頁面
      Given 系統中有以下頁面：
        | id       | author | title     | status |
        | PAGE-001 | Alice  | Old Title | DRAFT  |
      When 未認證用戶更新頁面 "PAGE-001"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 只有作者本人或 Editor 以上可更新

    Example: 作者可更新自己的頁面
      Given 系統中有以下頁面：
        | id       | author | title     | status |
        | PAGE-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"，標題為 "New Title"
      Then 操作成功
      And 頁面 "PAGE-001" 的 title rendered 應為 "New Title"

    Example: Editor 可更新他人的頁面
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title     | status |
        | PAGE-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Charlie" 更新頁面 "PAGE-001"，標題為 "Editor Changed"
      Then 操作成功
      And 頁面 "PAGE-001" 的 title rendered 應為 "Editor Changed"

    Example: 其他 Author 無法更新他人的頁面
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title     | status |
        | PAGE-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Bob" 更新頁面 "PAGE-001"，標題為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 頁面必須存在

    Example: 更新不存在的頁面回傳 404
      When 用戶 "Alice" 更新頁面 "NONEXIST"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新頁面內容
      Given 系統中有以下頁面：
        | id       | author | title   | content     | status |
        | PAGE-001 | Alice  | My Page | Old content | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | content     |
        | New content |
      Then 操作成功
      And 頁面 "PAGE-001" 的 content raw 應為 "New content"

    Example: 更新頁面摘要
      Given 系統中有以下頁面：
        | id       | author | title   | excerpt      | status |
        | PAGE-001 | Alice  | My Page | Old excerpt  | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | excerpt     |
        | New excerpt |
      Then 操作成功
      And 頁面 "PAGE-001" 的 excerpt raw 應為 "New excerpt"

    Example: 更新頁面 slug
      Given 系統中有以下頁面：
        | id       | author | title   | slug     | status |
        | PAGE-001 | Alice  | My Page | my-page  | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | slug       |
        | new-slug   |
      Then 操作成功
      And 頁面 "PAGE-001" 的 slug 應為 "new-slug"

  # ==========================================================
  # Comment status / Ping status
  # ==========================================================

  Rule: 後置（更新）- 可更新留言與 pingback 狀態

    Example: 更新留言狀態為 closed
      Given 系統中有以下頁面：
        | id       | author | title   | comment_status | status |
        | PAGE-001 | Alice  | My Page | open           | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | comment_status |
        | closed         |
      Then 操作成功
      And 頁面 "PAGE-001" 的 comment_status 應為 "closed"

    Example: 更新 ping status 為 closed
      Given 系統中有以下頁面：
        | id       | author | title   | ping_status | status |
        | PAGE-001 | Alice  | My Page | open        | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | ping_status |
        | closed      |
      Then 操作成功
      And 頁面 "PAGE-001" 的 ping_status 應為 "closed"

  # ==========================================================
  # 狀態變更
  # ==========================================================

  Rule: 後置（狀態）- Author 可將自己的頁面從 draft 發布

    Example: Author 將 draft 頁面發布
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | status  |
        | publish |
      Then 操作成功
      And 頁面 "PAGE-001" 的狀態應為 "PUBLISH"
      And 頁面 "PAGE-001" 的 date 不為空

  Rule: 前置（角色限制）- Contributor 無法將頁面狀態改為 publish

    Example: Contributor 無法將自己的頁面發布
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下頁面：
        | id       | author | title    | status |
        | PAGE-002 | Dave   | My Draft | DRAFT  |
      When 用戶 "Dave" 更新頁面 "PAGE-002"：
        | status  |
        | publish |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法將頁面設為 private
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下頁面：
        | id       | author | title    | status |
        | PAGE-002 | Dave   | My Draft | DRAFT  |
      When 用戶 "Dave" 更新頁面 "PAGE-002"：
        | status  |
        | private |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 父頁面階層 (parent)
  # ==========================================================

  Rule: 後置（階層）- 可變更父頁面

    Example: 將頂層頁面移至另一頁面之下
      Given 系統中有以下頁面：
        | id       | author | title       | parent | status |
        | PAGE-001 | Alice  | Parent Page |        | PUBLISH |
        | PAGE-002 | Alice  | My Page     |        | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-002"：
        | parent   |
        | PAGE-001 |
      Then 操作成功
      And 頁面 "PAGE-002" 的 parent 應為 "PAGE-001"

    Example: 將子頁面移至頂層
      Given 系統中有以下頁面：
        | id       | author | title      | parent   | status |
        | PAGE-001 | Alice  | Parent     |          | PUBLISH |
        | PAGE-002 | Alice  | Child Page | PAGE-001 | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-002"：
        | parent |
        | 0      |
      Then 操作成功
      And 頁面 "PAGE-002" 的 parent 應為 0

  Rule: 前置（階層限制）- parent 不可設為自身

    Example: 不可將頁面的 parent 設為自身
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | parent   |
        | PAGE-001 |
      Then 操作失敗
      And 錯誤訊息應為 "page cannot be its own parent"

    Example: parent 指向不存在的頁面應失敗
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | parent   |
        | NONEXIST |
      Then 操作失敗
      And 錯誤訊息應為 "parent page not found"

  # ==========================================================
  # 選單排序 (menu_order)
  # ==========================================================

  Rule: 後置（選單排序）- 可更新 menu_order

    Example: 更新頁面的 menu_order
      Given 系統中有以下頁面：
        | id       | author | title   | menu_order | status |
        | PAGE-001 | Alice  | My Page | 0          | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | menu_order |
        | 10         |
      Then 操作成功
      And 頁面 "PAGE-001" 的 menu_order 應為 10

  # ==========================================================
  # 頁面模板 (template)
  # ==========================================================

  Rule: 後置（模板）- 可變更頁面模板

    Example: 變更頁面模板
      Given 系統中有以下頁面：
        | id       | author | title   | template | status |
        | PAGE-001 | Alice  | My Page |          | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | template   |
        | full-width |
      Then 操作成功
      And 頁面 "PAGE-001" 的 template 應為 "full-width"

    Example: 無效的 template 值應失敗
      Given 系統中有以下頁面：
        | id       | author | title   | template | status |
        | PAGE-001 | Alice  | My Page |          | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | template              |
        | nonexistent-template  |
      Then 操作失敗
      And 錯誤訊息應為 "invalid page template"

  # ==========================================================
  # 指定作者 (Editor+ only)
  # ==========================================================

  Rule: 前置（角色限制）- 只有 Editor 以上可變更作者

    Example: Editor 可將頁面轉讓給他人
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      When 用戶 "Charlie" 更新頁面 "PAGE-001"，author 為用戶 "Bob" 的 ID
      Then 操作成功
      And 頁面 "PAGE-001" 的 author 應為用戶 "Bob" 的 ID

    Example: Author 無法將頁面轉讓給他人
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"，author 為用戶 "Bob" 的 ID
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 密碼保護
  # ==========================================================

  Rule: 後置（密碼）- 可新增或移除密碼保護

    Example: 為頁面設定密碼保護
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | password    |
        | newpassword |
      Then 操作成功
      And 頁面 "PAGE-001" 的 content 的 protected 應為 true

    Example: 移除密碼保護（傳入空字串）
      Given 系統中有以下密碼保護頁面：
        | id       | author | title   | status  | password |
        | PAGE-001 | Alice  | My Page | PUBLISH | secret   |
      When 用戶 "Alice" 更新頁面 "PAGE-001"：
        | password |
        |          |
      Then 操作成功
      And 頁面 "PAGE-001" 的 content 的 protected 應為 false

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新頁面的 meta
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"，meta 為 {"custom_key": "custom_value"}
      Then 操作成功
      And 頁面 "PAGE-001" 的 meta 應包含 "custom_key" 為 "custom_value"

  # ==========================================================
  # modified 自動更新
  # ==========================================================

  Rule: 後置（時間戳）- modified 自動更新

    Example: 更新頁面後 modified 應改變
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      When 用戶 "Alice" 更新頁面 "PAGE-001"，標題為 "Updated Page"
      Then 操作成功
      And 頁面 "PAGE-001" 的 modified 應晚於建立時間
