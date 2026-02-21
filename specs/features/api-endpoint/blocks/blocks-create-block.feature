Feature: 建立區塊
  作為編輯以上角色的用戶
  我想要建立一個可重複使用區塊
  以便在多篇文章中重複使用相同的內容區塊

  # 參考: https://developer.wordpress.org/rest-api/reference/blocks/#create-a-block

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立區塊
      When 未認證用戶建立區塊，標題為 "CTA Button"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Editor 以上可建立區塊

    Example: Subscriber 無法建立區塊
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 建立區塊，標題為 "CTA Button"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立區塊
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立區塊，標題為 "CTA Button"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立區塊，標題為 "CTA Button"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- 標題為必填

    Example: 未提供標題無法建立區塊
      When 用戶 "Charlie" 建立區塊但未提供標題
      Then 操作失敗
      And 錯誤訊息應為 "title is required"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設狀態為 draft，類型為 wp_block

    Example: 不指定狀態時區塊預設為 draft
      When 用戶 "Charlie" 建立區塊，標題為 "CTA Button"
      Then 操作成功
      And 區塊的狀態應為 "DRAFT"
      And 區塊的 type 應為 "wp_block"

    Example: Editor 建立區塊後 author 為自己
      When 用戶 "Charlie" 建立區塊，標題為 "Hero Section"
      Then 操作成功
      And 區塊的 author 應為用戶 "Charlie" 的 ID

  # ==========================================================
  # 建立包含內容的區塊
  # ==========================================================

  Rule: 後置（內容）- 可建立包含 block markup 內容的區塊

    Example: 建立區塊並提供內容
      When 用戶 "Charlie" 建立區塊，標題為 "CTA Button"，content 為 "<!-- wp:paragraph --><p>Click here</p><!-- /wp:paragraph -->"
      Then 操作成功
      And 區塊的 content raw 應為 "<!-- wp:paragraph --><p>Click here</p><!-- /wp:paragraph -->"

    Example: 建立區塊不提供內容
      When 用戶 "Charlie" 建立區塊，標題為 "Empty Block"
      Then 操作成功
      And 區塊的 content raw 應為空

  # ==========================================================
  # Slug 自動生成
  # ==========================================================

  Rule: 後置（slug）- 自動生成 slug

    Example: 建立區塊時自動產生 slug
      When 用戶 "Charlie" 建立區塊，標題為 "CTA Button"
      Then 操作成功
      And 區塊的 slug 不為空

    Example: slug 重複時自動加數字後綴
      Given 系統中已有區塊，slug 為 "cta-button"
      When 用戶 "Charlie" 建立區塊，標題為 "CTA Button"
      Then 操作成功
      And 區塊的 slug 應為 "cta-button-2"

    Example: 可自訂 slug
      When 用戶 "Charlie" 建立區塊，標題為 "CTA Button"，slug 為 "my-custom-cta"
      Then 操作成功
      And 區塊的 slug 應為 "my-custom-cta"

  # ==========================================================
  # 狀態設定
  # ==========================================================

  Rule: 後置（狀態）- Editor 可指定區塊狀態

    Example: Editor 建立區塊並直接發布
      When 用戶 "Charlie" 建立區塊，標題為 "Published Block"，狀態為 "publish"
      Then 操作成功
      And 區塊的狀態應為 "PUBLISH"
      And 區塊的 date 不為空

    Example: Editor 建立 private 區塊
      When 用戶 "Charlie" 建立區塊，標題為 "Private Block"，狀態為 "private"
      Then 操作成功
      And 區塊的狀態應為 "PRIVATE"

    Example: Editor 建立 pending 區塊
      When 用戶 "Charlie" 建立區塊，標題為 "Pending Block"，狀態為 "pending"
      Then 操作成功
      And 區塊的狀態應為 "PENDING"

    Example: Administrator 建立排程區塊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 建立區塊，標題為 "Scheduled Block"，狀態為 "future"，date 為 "2026-03-01T10:00:00"
      Then 操作成功
      And 區塊的狀態應為 "FUTURE"
      And 區塊的 date 應為 "2026-03-01T10:00:00"

  # ==========================================================
  # 密碼保護
  # ==========================================================

  Rule: 後置（密碼保護）- 可建立密碼保護的區塊

    Example: 建立密碼保護區塊
      When 用戶 "Charlie" 建立區塊，標題為 "Secret Block"，密碼為 "mypassword"
      Then 操作成功
      And 區塊的 content 的 protected 應為 true

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可設定自訂中繼資料

    Example: 建立區塊並設定 meta
      When 用戶 "Charlie" 建立區塊，標題為 "Meta Block"，meta 為 {"sync_status": "synced"}
      Then 操作成功
      And 區塊的 meta 應包含 "sync_status" 為 "synced"

  # ==========================================================
  # 完整欄位
  # ==========================================================

  Rule: 後置（完整欄位）- 可建立包含所有欄位的區塊

    Example: 建立包含完整欄位的區塊
      When 用戶 "Charlie" 建立區塊：
        | title      | content                                                          | status | slug       |
        | Full Block | <!-- wp:paragraph --><p>Full content</p><!-- /wp:paragraph -->    | draft  | full-block |
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Full Block"
      And 查詢結果應包含欄位 "type" 為 "wp_block"
      And 查詢結果應包含欄位 "slug" 為 "full-block"
