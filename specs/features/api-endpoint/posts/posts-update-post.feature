Feature: 更新文章
  作為文章作者或編輯
  我想要更新文章的標題、內容、狀態或其他屬性
  以便修正或改善文章

  # 參考: https://developer.wordpress.org/rest-api/reference/posts/#update-a-post

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新文章
      Given 系統中有以下文章：
        | id       | author | title     | status |
        | POST-001 | Alice  | Old Title | DRAFT  |
      When 未認證用戶更新文章 "POST-001"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 只有作者本人或 Editor 以上可更新

    Example: 作者可更新自己的文章
      Given 系統中有以下文章：
        | id       | author | title     | status |
        | POST-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"，標題為 "New Title"
      Then 操作成功
      And 文章 "POST-001" 的 title rendered 應為 "New Title"

    Example: Editor 可更新他人的文章
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title     | status |
        | POST-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Charlie" 更新文章 "POST-001"，標題為 "Editor Changed"
      Then 操作成功
      And 文章 "POST-001" 的 title rendered 應為 "Editor Changed"

    Example: 其他 Author 無法更新他人的文章
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title     | status |
        | POST-001 | Alice  | Old Title | DRAFT  |
      When 用戶 "Bob" 更新文章 "POST-001"，標題為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 文章必須存在

    Example: 更新不存在的文章回傳 404
      When 用戶 "Alice" 更新文章 "NONEXIST"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新文章內容
      Given 系統中有以下文章：
        | id       | author | title   | content     | status |
        | POST-001 | Alice  | My Post | Old content | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | content     |
        | New content |
      Then 操作成功
      And 文章 "POST-001" 的 content raw 應為 "New content"

    Example: 更新文章摘要
      Given 系統中有以下文章：
        | id       | author | title   | excerpt      | status |
        | POST-001 | Alice  | My Post | Old excerpt  | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | excerpt     |
        | New excerpt |
      Then 操作成功
      And 文章 "POST-001" 的 excerpt raw 應為 "New excerpt"

    Example: 更新文章 slug
      Given 系統中有以下文章：
        | id       | author | title   | slug     | status |
        | POST-001 | Alice  | My Post | my-post  | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | slug       |
        | new-slug   |
      Then 操作成功
      And 文章 "POST-001" 的 slug 應為 "new-slug"

  # ==========================================================
  # Comment status / Ping status
  # ==========================================================

  Rule: 後置（更新）- 可更新留言與 pingback 狀態

    Example: 更新留言狀態為 closed
      Given 系統中有以下文章：
        | id       | author | title   | comment_status | status |
        | POST-001 | Alice  | My Post | open           | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | comment_status |
        | closed         |
      Then 操作成功
      And 文章 "POST-001" 的 comment_status 應為 "closed"

    Example: 更新 ping status 為 closed
      Given 系統中有以下文章：
        | id       | author | title   | ping_status | status |
        | POST-001 | Alice  | My Post | open        | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | ping_status |
        | closed      |
      Then 操作成功
      And 文章 "POST-001" 的 ping_status 應為 "closed"

  # ==========================================================
  # 狀態變更
  # ==========================================================

  Rule: 後置（狀態）- Author 可將自己的文章從 draft 發布

    Example: Author 將 draft 文章發布
      Given 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | status  |
        | publish |
      Then 操作成功
      And 文章 "POST-001" 的狀態應為 "PUBLISH"
      And 文章 "POST-001" 的 date 不為空

  Rule: 前置（角色限制）- Contributor 無法將文章狀態改為 publish

    Example: Contributor 無法將自己的文章發布
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下文章：
        | id       | author | title    | status |
        | POST-002 | Dave   | My Draft | DRAFT  |
      When 用戶 "Dave" 更新文章 "POST-002"：
        | status  |
        | publish |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法將文章設為 private
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下文章：
        | id       | author | title    | status |
        | POST-002 | Dave   | My Draft | DRAFT  |
      When 用戶 "Dave" 更新文章 "POST-002"：
        | status  |
        | private |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 置頂 (sticky)
  # ==========================================================

  Rule: 前置（角色限制）- 只有 Editor 以上可變更 sticky

    Example: Editor 可將文章設為置頂
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title   | sticky | status  |
        | POST-001 | Alice  | My Post | false  | PUBLISH |
      When 用戶 "Charlie" 更新文章 "POST-001"：
        | sticky |
        | true   |
      Then 操作成功
      And 文章 "POST-001" 的 sticky 應為 true

    Example: Editor 可取消置頂
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title   | sticky | status  |
        | POST-001 | Alice  | My Post | true   | PUBLISH |
      When 用戶 "Charlie" 更新文章 "POST-001"：
        | sticky |
        | false  |
      Then 操作成功
      And 文章 "POST-001" 的 sticky 應為 false

    Example: Author 無法變更 sticky
      Given 系統中有以下文章：
        | id       | author | title   | sticky | status  |
        | POST-001 | Alice  | My Post | false  | PUBLISH |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | sticky |
        | true   |
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 文章格式 (format)
  # ==========================================================

  Rule: 後置（格式）- 可變更文章格式

    Example: 將文章格式改為 gallery
      Given 系統中有以下文章：
        | id       | author | title   | format   | status |
        | POST-001 | Alice  | My Post | standard | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | format  |
        | gallery |
      Then 操作成功
      And 文章 "POST-001" 的 format 應為 "gallery"

    Example: 無效的 format 值應失敗
      Given 系統中有以下文章：
        | id       | author | title   | format   | status |
        | POST-001 | Alice  | My Post | standard | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | format  |
        | invalid |
      Then 操作失敗
      And 錯誤訊息應為 "invalid post format"

  # ==========================================================
  # 分類與標籤 (categories, tags)
  # ==========================================================

  Rule: 後置（分類法）- 更新文章的分類和標籤關聯

    Example: 更新文章的分類（取代現有）
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
        | CAT-02 | 生活 | life |
      And 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      When 用戶 "Alice" 更新文章 "POST-001"，categories 為 ["CAT-02"]
      Then 操作成功
      And 文章 "POST-001" 的 categories 應包含 "CAT-02"
      And 文章 "POST-001" 的 categories 不應包含 "CAT-01"

    Example: 更新文章的標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
        | TAG-02 | React  | react  |
      And 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      And 文章 "POST-001" 關聯標籤 "TAG-01"
      When 用戶 "Alice" 更新文章 "POST-001"，tags 為 ["TAG-02"]
      Then 操作成功
      And 文章 "POST-001" 的 tags 應包含 "TAG-02"
      And 文章 "POST-001" 的 tags 不應包含 "TAG-01"

    Example: 傳入空陣列移除所有分類
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
      And 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      When 用戶 "Alice" 更新文章 "POST-001"，categories 為 []
      Then 操作成功
      And 文章 "POST-001" 的 categories 應為空陣列

  # ==========================================================
  # 指定作者 (Editor+ only)
  # ==========================================================

  Rule: 前置（角色限制）- 只有 Editor 以上可變更作者

    Example: Editor 可將文章轉讓給他人
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      When 用戶 "Charlie" 更新文章 "POST-001"，author 為用戶 "Bob" 的 ID
      Then 操作成功
      And 文章 "POST-001" 的 author 應為用戶 "Bob" 的 ID

    Example: Author 無法將文章轉讓給他人
      Given 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"，author 為用戶 "Bob" 的 ID
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 密碼保護
  # ==========================================================

  Rule: 後置（密碼）- 可新增或移除密碼保護

    Example: 為文章設定密碼保護
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | password    |
        | newpassword |
      Then 操作成功
      And 文章 "POST-001" 的 content 的 protected 應為 true

    Example: 移除密碼保護（傳入空字串）
      Given 系統中有以下密碼保護文章：
        | id       | author | title   | status  | password |
        | POST-001 | Alice  | My Post | PUBLISH | secret   |
      When 用戶 "Alice" 更新文章 "POST-001"：
        | password |
        |          |
      Then 操作成功
      And 文章 "POST-001" 的 content 的 protected 應為 false

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新文章的 meta
      Given 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"，meta 為 {"custom_key": "custom_value"}
      Then 操作成功
      And 文章 "POST-001" 的 meta 應包含 "custom_key" 為 "custom_value"

  # ==========================================================
  # modified 自動更新
  # ==========================================================

  Rule: 後置（時間戳）- modified 自動更新

    Example: 更新文章後 modified 應改變
      Given 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      When 用戶 "Alice" 更新文章 "POST-001"，標題為 "Updated Post"
      Then 操作成功
      And 文章 "POST-001" 的 modified 應晚於建立時間
