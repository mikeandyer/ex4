Feature: 建立文章
  作為已認證的用戶
  我想要建立新的文章
  以便分享內容

  # 參考: https://developer.wordpress.org/rest-api/reference/posts/#create-a-post

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立文章
      When 未認證用戶建立文章，標題為 "New Post"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- Subscriber 無法建立文章

    Example: Subscriber 無法建立文章
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Eve" 建立文章，標題為 "My Post"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 輸入驗證
  # ==========================================================

  Rule: 前置（驗證）- title 為必填

    Example: 未提供標題無法建立文章
      When 用戶 "Alice" 建立文章但未提供標題
      Then 操作失敗
      And 錯誤訊息應為 "title is required"

  Rule: 前置（驗證）- title 不得超過 200 個字元

    Example: 標題超過 200 個字元無法建立文章
      When 用戶 "Alice" 建立文章，標題為 201 個字的字串
      Then 操作失敗
      And 錯誤訊息應為 "title must not exceed 200 characters"

  Rule: 前置（驗證）- format 必須為有效值

    Example: 無效的 format 值無法建立文章
      When 用戶 "Alice" 建立文章，標題為 "My Post"，format 為 "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid post format"

  Rule: 前置（驗證）- categories 中的 term ID 必須有效

    Example: 無效的 category ID 建立文章應失敗
      When 用戶 "Alice" 建立文章，標題為 "Test Post"，categories 為 ["INVALID-CAT"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid term id"

  # ==========================================================
  # 基本建立
  # ==========================================================

  Rule: 後置（建立）- Author 可建立文章（預設 DRAFT）

    Example: Author 建立文章，預設狀態為 draft
      When 用戶 "Alice" 建立文章，標題為 "My Draft Post"
      Then 操作成功
      And 文章的狀態應為 "draft"

    Example: 建立文章後回應包含 type 為 "post"
      When 用戶 "Alice" 建立文章，標題為 "Type Post"
      Then 操作成功
      And 文章的 type 應為 "post"

    Example: 建立文章後 comment_status 預設為 "open"
      When 用戶 "Alice" 建立文章，標題為 "Comment Post"
      Then 操作成功
      And 文章的 comment_status 應為 "open"

    Example: 建立文章後 slug 自動生成
      When 用戶 "Alice" 建立文章，標題為 "Auto Slug Post"
      Then 操作成功
      And 文章的 slug 不為空

    Example: 建立文章後 author 應為發起者的 ID
      When 用戶 "Alice" 建立文章，標題為 "Author Post"
      Then 操作成功
      And 文章的 author 應為用戶 "Alice" 的 ID

  # ==========================================================
  # 狀態：發布
  # ==========================================================

  Rule: 後置（發布）- Author 可發布文章

    Example: Author 可建立 publish 狀態的文章
      When 用戶 "Alice" 建立文章，標題為 "Published Post"，狀態為 "publish"
      Then 操作成功
      And 文章的狀態應為 "publish"

    Example: 發布文章後 date 不為空
      When 用戶 "Alice" 建立文章，標題為 "Published With Date"，狀態為 "publish"
      Then 操作成功
      And 文章的 date 不為空

  # ==========================================================
  # 角色限制：Contributor
  # ==========================================================

  Rule: 前置（角色限制）- Contributor 只能建立 draft 或 pending 狀態的文章

    Example: Contributor 可建立 draft 文章
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立文章，標題為 "Contributor Draft"，狀態為 "draft"
      Then 操作成功
      And 文章的狀態應為 "draft"

    Example: Contributor 可建立 pending 文章
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立文章，標題為 "Contributor Pending"，狀態為 "pending"
      Then 操作成功
      And 文章的狀態應為 "pending"

    Example: Contributor 無法建立 publish 文章
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立文章，標題為 "Contributor Publish"，狀態為 "publish"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立 private 文章
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立文章，標題為 "Contributor Private"，狀態為 "private"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 排程文章 (future)
  # ==========================================================

  Rule: 前置（排程）- status=future 時必須提供 date

    Example: 建立排程文章需提供 date
      When 用戶 "Alice" 建立文章，標題為 "Future Post"，狀態為 "future"，date 為 "2099-12-31T00:00:00"
      Then 操作成功
      And 文章的狀態應為 "future"

    Example: 建立排程文章但未提供 date 應失敗
      When 用戶 "Alice" 建立文章，標題為 "No Date Future"，狀態為 "future"
      Then 操作失敗
      And 錯誤訊息應為 "date is required for future status"

  # ==========================================================
  # Slug 自動生成與唯一性
  # ==========================================================

  Rule: 後置（slug）- slug 可自訂，重複時自動加數字後綴

    Example: 建立文章時可指定自訂 slug
      When 用戶 "Alice" 建立文章，標題為 "Custom Slug Post"，slug 為 "my-custom-slug"
      Then 操作成功
      And 文章的 slug 應為 "my-custom-slug"

    Example: 重複 slug 自動加數字後綴
      Given 系統中已有文章，slug 為 "hello-world"
      When 用戶 "Alice" 建立文章，標題為 "Hello World"
      Then 操作成功
      And 文章的 slug 應為 "hello-world-2"

  # ==========================================================
  # 文章格式 (format)
  # ==========================================================

  Rule: 後置（格式）- 可設定文章格式

    Example: 可建立 gallery 格式的文章
      When 用戶 "Alice" 建立文章，標題為 "Gallery Post"，format 為 "gallery"
      Then 操作成功
      And 文章的 format 應為 "gallery"

  # ==========================================================
  # 置頂 (sticky)
  # ==========================================================

  Rule: 前置（角色限制）- 只有 Editor 以上可設定 sticky

    Example: Editor 可建立置頂文章
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立文章，標題為 "Sticky Post"，sticky 為 true
      Then 操作成功
      And 文章的 sticky 應為 true

    Example: Author 無法建立置頂文章
      When 用戶 "Alice" 建立文章，標題為 "Non Sticky"，sticky 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 指定作者 (Editor+ only)
  # ==========================================================

  Rule: 前置（角色限制）- 只有 Editor 以上可指定他人為作者

    Example: Editor 可指定他人為作者
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      When 用戶 "Charlie" 建立文章，標題為 "Assigned Post"，author 為用戶 "Bob" 的 ID
      Then 操作成功
      And 文章的 author 應為用戶 "Bob" 的 ID

    Example: Author 無法指定他人為作者
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立文章，標題為 "Unauthorized Assign"，author 為用戶 "Bob" 的 ID
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 分類與標籤 (categories, tags)
  # ==========================================================

  Rule: 後置（分類法）- 建立文章時可關聯分類和標籤

    Example: 建立文章時可加入分類
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
      When 用戶 "Alice" 建立文章，標題為 "Tech Post"，categories 為 ["CAT-01"]
      Then 操作成功
      And 文章的 categories 應包含 "CAT-01"

    Example: 建立文章時可加入標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Alice" 建立文章，標題為 "Tagged Post"，tags 為 ["TAG-01"]
      Then 操作成功
      And 文章的 tags 應包含 "TAG-01"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 建立文章時可設定 meta

    Example: 建立文章時可設定 meta
      When 用戶 "Alice" 建立文章，標題為 "Meta Post"，meta 為 {"custom_key": "custom_value"}
      Then 操作成功
      And 文章的 meta 應包含 "custom_key" 為 "custom_value"

  # ==========================================================
  # 密碼保護
  # ==========================================================

  Rule: 後置（密碼）- 可建立密碼保護文章

    Example: 建立密碼保護文章後 content 的 protected 為 true
      When 用戶 "Alice" 建立文章，標題為 "Protected Post"，密碼為 "secret123"
      Then 操作成功
      And 文章的 content 的 protected 應為 true

  # ==========================================================
  # Ping Status
  # ==========================================================

  Rule: 後置（ping status）- 可設定 pingback 狀態

    Example: 建立文章時可設定 ping status 為 closed
      When 用戶 "Alice" 建立文章，標題為 "No Ping Post"，ping_status 為 "closed"
      Then 操作成功
      And 文章的 ping_status 應為 "closed"
