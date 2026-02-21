Feature: 渲染區塊
  作為具有編輯能力的用戶
  我想要在伺服器端渲染動態區塊
  以便在區塊編輯器中預覽區塊的輸出結果

  # 參考: https://developer.wordpress.org/rest-api/reference/rendered-blocks/#render-a-block

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_posts 能力

    Example: 未認證用戶無法渲染區塊
      When 未認證用戶渲染區塊 "core/latest-posts"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法渲染區塊
      Given 用戶 "Alice" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（權限）- Contributor 以上角色可渲染區塊

    Example: Contributor 可渲染區塊
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Bob" 渲染區塊 "core/latest-posts"
      Then 操作成功

    Example: Author 可渲染區塊
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Charlie" 渲染區塊 "core/latest-posts"
      Then 操作成功

    Example: Editor 可渲染區塊
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Dave" 渲染區塊 "core/latest-posts"
      Then 操作成功

    Example: Administrator 可渲染區塊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Admin" 渲染區塊 "core/latest-posts"
      Then 操作成功

  # ==========================================================
  # 區塊名稱（路徑參數）
  # ==========================================================

  Rule: 前置（區塊註冊）- 區塊必須已在系統中註冊

    Example: 渲染未註冊的區塊應失敗
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 渲染區塊 "custom/nonexistent-block"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

    Example: 無效的區塊名稱格式應失敗
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 渲染區塊 "invalid-name"
      Then 操作失敗
      And 錯誤訊息應為 "invalid block name"

  # ==========================================================
  # 動態區塊 vs 靜態區塊
  # ==========================================================

  Rule: 前置（動態區塊）- 僅動態區塊可透過此端點渲染

    Example: 渲染靜態區塊應失敗
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊靜態區塊 "core/paragraph"
      When 用戶 "Alice" 渲染區塊 "core/paragraph"
      Then 操作失敗
      And 錯誤訊息應為 "block is not dynamic"

  # ==========================================================
  # 基本渲染
  # ==========================================================

  Rule: 後置（渲染）- 成功渲染動態區塊並回傳 HTML

    Example: 渲染 latest-posts 區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      And 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | First Post  | PUBLISH |
        | POST-002 | Alice  | Second Post | PUBLISH |
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空
      And 查詢結果的 "rendered" 應為 HTML 字串

    Example: 渲染 archives 區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/archives"
      When 用戶 "Alice" 渲染區塊 "core/archives"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: 渲染 categories 區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/categories"
      And 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
        | CAT-02 | 生活 | life |
      When 用戶 "Alice" 渲染區塊 "core/categories"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

  # ==========================================================
  # 區塊屬性 (attributes)
  # ==========================================================

  Rule: 後置（屬性）- 可透過 attributes 自訂區塊渲染行為

    Example: 使用 attributes 自訂 latest-posts 顯示數量
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      And 系統中有 10 篇已發布文章
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"，attributes 為：
        | postsToShow |
        | 3           |
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: 使用 attributes 指定顯示日期
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      And 系統中有 5 篇已發布文章
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"，attributes 為：
        | displayPostDate |
        | true            |
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: 使用 attributes 設定 archives 以下拉選單顯示
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/archives"
      When 用戶 "Alice" 渲染區塊 "core/archives"，attributes 為：
        | displayAsDropdown |
        | true              |
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: 未提供 attributes 使用預設值
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

  # ==========================================================
  # Post ID 上下文
  # ==========================================================

  Rule: 後置（上下文）- 可透過 post_id 提供渲染上下文

    Example: 使用 post_id 提供文章上下文
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      And 系統中有以下文章：
        | id       | author | title        | status  |
        | POST-001 | Alice  | Context Post | PUBLISH |
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"，post_id 為 "POST-001"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

  Rule: 前置（存在性）- post_id 對應的文章必須存在

    Example: post_id 不存在應失敗
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"，post_id 為 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # Context 參數
  # ==========================================================

  Rule: 後置（context）- 支援 view 與 edit context

    Example: view context 渲染區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: edit context 渲染區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

  # ==========================================================
  # 回應結構
  # ==========================================================

  Rule: 後置（回應）- 回應包含 rendered 欄位

    Example: 渲染結果僅包含 rendered 欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/latest-posts"
      When 用戶 "Alice" 渲染區塊 "core/latest-posts"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered"
      And 查詢結果的 "rendered" 應為字串類型

  # ==========================================================
  # 常見動態區塊
  # ==========================================================

  Rule: 後置（渲染）- 支援渲染各種已註冊的動態區塊

    Example: 渲染 search 區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/search"
      When 用戶 "Alice" 渲染區塊 "core/search"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: 渲染 tag-cloud 區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/tag-cloud"
      When 用戶 "Alice" 渲染區塊 "core/tag-cloud"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: 渲染 calendar 區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/calendar"
      When 用戶 "Alice" 渲染區塊 "core/calendar"
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空

    Example: 渲染 rss 區塊搭配屬性
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中已註冊動態區塊 "core/rss"
      When 用戶 "Alice" 渲染區塊 "core/rss"，attributes 為：
        | feedURL                        | itemsToShow |
        | https://example.com/feed       | 5           |
      Then 操作成功
      And 查詢結果應包含欄位 "rendered" 不為空
