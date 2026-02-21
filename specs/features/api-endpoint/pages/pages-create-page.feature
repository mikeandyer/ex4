Feature: 建立頁面
  作為投稿者以上角色的用戶
  我想要建立一個新頁面
  以便發布靜態內容到網站上

  # 參考: https://developer.wordpress.org/rest-api/reference/pages/#create-a-page

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立頁面
      When 未認證用戶建立頁面，標題為 "About Us"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- Subscriber 無法建立頁面

    Example: Subscriber 無法建立頁面
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 建立頁面，標題為 "About Us"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- 標題為必填

    Example: 未提供標題無法建立頁面
      When 用戶 "Alice" 建立頁面但未提供標題
      Then 操作失敗
      And 錯誤訊息應為 "title is required"

    Example: 標題超過 200 字無法建立頁面
      When 用戶 "Alice" 建立頁面，標題為 201 個字的字串
      Then 操作失敗
      And 錯誤訊息應為 "title must not exceed 200 characters"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設狀態為 draft，type 為 page

    Example: 不指定狀態時頁面預設為 draft
      When 用戶 "Alice" 建立頁面，標題為 "About Us"
      Then 操作成功
      And 頁面的狀態應為 "DRAFT"
      And 頁面的 author 應為用戶 "Alice" 的 ID
      And 頁面的 comment_status 應為 "open"
      And 頁面的 ping_status 應為 "open"
      And 頁面的 menu_order 應為 0
      And 頁面的 parent 應為 0
      And 頁面的 type 應為 "page"

  # ==========================================================
  # Slug 自動生成
  # ==========================================================

  Rule: 後置（slug）- 自動生成 slug

    Example: 建立頁面時自動產生 slug
      When 用戶 "Alice" 建立頁面，標題為 "About Us"
      Then 操作成功
      And 頁面的 slug 不為空

    Example: slug 重複時自動加數字後綴
      Given 系統中已有頁面，slug 為 "about-us"
      When 用戶 "Alice" 建立頁面，標題為 "About Us"
      Then 操作成功
      And 頁面的 slug 應為 "about-us-2"

    Example: 可自訂 slug
      When 用戶 "Alice" 建立頁面，標題為 "About"，slug 為 "custom-about"
      Then 操作成功
      And 頁面的 slug 應為 "custom-about"

  # ==========================================================
  # 狀態設定 — Author / Editor
  # ==========================================================

  Rule: 後置（狀態）- Author 可直接發布頁面

    Example: Author 建立頁面並直接發布
      When 用戶 "Alice" 建立頁面，標題為 "Published Page"，狀態為 "publish"
      Then 操作成功
      And 頁面的狀態應為 "PUBLISH"
      And 頁面的 date 不為空

    Example: Author 建立 private 頁面
      When 用戶 "Alice" 建立頁面，標題為 "Private Page"，狀態為 "private"
      Then 操作成功
      And 頁面的狀態應為 "PRIVATE"

  Rule: 後置（狀態）- Editor 可發布任何頁面

    Example: Editor 建立頁面並直接發布
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立頁面，標題為 "Editor Page"，狀態為 "publish"
      Then 操作成功
      And 頁面的狀態應為 "PUBLISH"

  # ==========================================================
  # Contributor 限制
  # ==========================================================

  Rule: 前置（角色限制）- Contributor 只能設定 draft 或 pending

    Example: Contributor 建立 draft 頁面
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立頁面，標題為 "Draft Page"，狀態為 "draft"
      Then 操作成功
      And 頁面的狀態應為 "DRAFT"

    Example: Contributor 建立 pending 頁面
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立頁面，標題為 "Pending Page"，狀態為 "pending"
      Then 操作成功
      And 頁面的狀態應為 "PENDING"

    Example: Contributor 無法直接發布頁面
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立頁面，標題為 "Cannot Publish"，狀態為 "publish"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立 private 頁面
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立頁面，標題為 "Cannot Private"，狀態為 "private"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 密碼保護
  # ==========================================================

  Rule: 後置（密碼保護）- 可建立密碼保護的頁面

    Example: 建立密碼保護頁面
      When 用戶 "Alice" 建立頁面，標題為 "Secret Page"，密碼為 "mypassword"
      Then 操作成功
      And 頁面的 content 的 protected 應為 true

  # ==========================================================
  # 排程發布 (status=future)
  # ==========================================================

  Rule: 後置（排程）- 可排程發布頁面

    Example: 建立排程發布頁面
      When 用戶 "Alice" 建立頁面，標題為 "Scheduled Page"，狀態為 "future"，date 為 "2026-03-01T10:00:00"
      Then 操作成功
      And 頁面的狀態應為 "FUTURE"
      And 頁面的 date 應為 "2026-03-01T10:00:00"

    Example: 排程發布未提供發布時間
      When 用戶 "Alice" 建立頁面，標題為 "No Date"，狀態為 "future"
      Then 操作失敗
      And 錯誤訊息應為 "date is required for future status"

  # ==========================================================
  # 父頁面階層 (parent)
  # ==========================================================

  Rule: 後置（階層）- 可設定父頁面建立階層結構

    Example: 建立子頁面（指定父頁面）
      Given 系統中有以下頁面：
        | id       | author | title       | status  |
        | PAGE-001 | Alice  | Parent Page | PUBLISH |
      When 用戶 "Alice" 建立頁面，標題為 "Child Page"，parent 為 "PAGE-001"
      Then 操作成功
      And 頁面的 parent 應為 "PAGE-001"

    Example: 建立多層子頁面
      Given 系統中有以下頁面：
        | id       | author | title       | parent   | status  |
        | PAGE-001 | Alice  | Level 1     |          | PUBLISH |
        | PAGE-002 | Alice  | Level 2     | PAGE-001 | PUBLISH |
      When 用戶 "Alice" 建立頁面，標題為 "Level 3"，parent 為 "PAGE-002"
      Then 操作成功
      And 頁面的 parent 應為 "PAGE-002"

    Example: 指定不存在的父頁面應失敗
      When 用戶 "Alice" 建立頁面，標題為 "Orphan Page"，parent 為 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "parent page not found"

  # ==========================================================
  # 選單排序 (menu_order)
  # ==========================================================

  Rule: 後置（選單排序）- 可設定選單排序

    Example: 建立頁面並指定 menu_order
      When 用戶 "Alice" 建立頁面，標題為 "First Page"，menu_order 為 1
      Then 操作成功
      And 頁面的 menu_order 應為 1

    Example: 建立頁面並指定較大的 menu_order
      When 用戶 "Alice" 建立頁面，標題為 "Last Page"，menu_order 為 99
      Then 操作成功
      And 頁面的 menu_order 應為 99

  # ==========================================================
  # 頁面模板 (template)
  # ==========================================================

  Rule: 後置（模板）- 可指定頁面模板

    Example: 建立頁面並指定模板
      When 用戶 "Alice" 建立頁面，標題為 "Full Width Page"，template 為 "full-width"
      Then 操作成功
      And 頁面的 template 應為 "full-width"

    Example: 無效的 template 值
      When 用戶 "Alice" 建立頁面，標題為 "Bad Template"，template 為 "nonexistent-template"
      Then 操作失敗
      And 錯誤訊息應為 "invalid page template"

  # ==========================================================
  # Ping status
  # ==========================================================

  Rule: 後置（ping_status）- 可設定 pingback 狀態

    Example: 建立頁面時關閉 pingback
      When 用戶 "Alice" 建立頁面，標題為 "No Ping"，ping_status 為 "closed"
      Then 操作成功
      And 頁面的 ping_status 應為 "closed"

  # ==========================================================
  # 指定作者 (Editor+ only)
  # ==========================================================

  Rule: 前置（角色限制）- 只有 Editor 以上可指定他人為作者

    Example: Editor 可指定他人為作者
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立頁面，標題為 "Ghost Written"，author 為用戶 "Alice" 的 ID
      Then 操作成功
      And 頁面的 author 應為用戶 "Alice" 的 ID

    Example: Author 無法指定他人為作者
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立頁面，標題為 "Ghost Written"，author 為用戶 "Bob" 的 ID
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 自訂中繼資料 (meta)
  # ==========================================================

  Rule: 後置（meta）- 可設定自訂中繼資料

    Example: 建立頁面並設定 meta
      When 用戶 "Alice" 建立頁面，標題為 "Meta Page"，meta 為 {"custom_field": "custom_value"}
      Then 操作成功
      And 頁面的 meta 應包含 "custom_field" 為 "custom_value"

  # ==========================================================
  # 完整欄位
  # ==========================================================

  Rule: 後置（完整欄位）- 可建立包含所有欄位的頁面

    Example: 建立包含完整欄位的頁面
      Given 系統中有以下頁面：
        | id       | author | title       | status  |
        | PAGE-001 | Alice  | Parent Page | PUBLISH |
      When 用戶 "Alice" 建立頁面：
        | title     | content              | excerpt      | status | comment_status | ping_status | parent   | menu_order | template   |
        | Full Page | This is the content. | Short intro. | draft  | closed         | closed      | PAGE-001 | 5          | full-width |
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Full Page"
      And 查詢結果應包含欄位 "comment_status" 為 "closed"
      And 查詢結果應包含欄位 "ping_status" 為 "closed"
      And 頁面的 parent 應為 "PAGE-001"
      And 頁面的 menu_order 應為 5
      And 頁面的 template 應為 "full-width"
