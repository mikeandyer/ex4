Feature: 建立標籤
  作為編輯以上角色的用戶
  我想要建立一個新標籤
  以便為文章加上分類標記

  # 參考: https://developer.wordpress.org/rest-api/reference/tags/#create-a-tag

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立標籤
      When 未認證用戶建立標籤，名稱為 "NextJS"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 manage_categories 能力（Editor 以上）

    Example: Author 無法建立標籤
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立標籤，名稱為 "NextJS"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立標籤
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立標籤，名稱為 "NextJS"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立標籤
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 建立標籤，名稱為 "NextJS"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- 名稱為必填

    Example: 未提供名稱無法建立標籤
      When 用戶 "Charlie" 建立標籤但未提供名稱
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

    Example: 名稱為空字串無法建立標籤
      When 用戶 "Charlie" 建立標籤，名稱為 ""
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 建立標籤的預設值

    Example: 建立標籤時 taxonomy 固定為 post_tag
      When 用戶 "Charlie" 建立標籤，名稱為 "NextJS"
      Then 操作成功
      And 標籤的 taxonomy 應為 "post_tag"
      And 標籤的 count 應為 0
      And 標籤的 description 應為 ""

  # ==========================================================
  # Slug 自動生成
  # ==========================================================

  Rule: 後置（slug）- 自動生成 slug

    Example: 建立標籤時自動產生 slug
      When 用戶 "Charlie" 建立標籤，名稱為 "Web Development"
      Then 操作成功
      And 標籤的 slug 不為空

    Example: slug 重複時自動加數字後綴
      Given 系統中已有標籤，slug 為 "nextjs"
      When 用戶 "Charlie" 建立標籤，名稱為 "NextJS"
      Then 操作成功
      And 標籤的 slug 應為 "nextjs-2"

    Example: 可自訂 slug
      When 用戶 "Charlie" 建立標籤，名稱為 "NextJS 框架"，slug 為 "custom-nextjs"
      Then 操作成功
      And 標籤的 slug 應為 "custom-nextjs"

  # ==========================================================
  # 描述 (description)
  # ==========================================================

  Rule: 後置（描述）- 可設定標籤描述

    Example: 建立標籤並設定描述
      When 用戶 "Charlie" 建立標籤，名稱為 "NextJS"，description 為 "React 全端框架"
      Then 操作成功
      And 標籤的 description 應為 "React 全端框架"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可設定自訂中繼資料

    Example: 建立標籤並設定 meta
      When 用戶 "Charlie" 建立標籤，名稱為 "NextJS"，meta 為 {"color": "blue"}
      Then 操作成功
      And 標籤的 meta 應包含 "color" 為 "blue"

  # ==========================================================
  # Administrator 角色
  # ==========================================================

  Rule: 後置（角色）- Administrator 可建立標籤

    Example: Administrator 建立標籤
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 建立標籤，名稱為 "管理員標籤"
      Then 操作成功
      And 標籤的名稱應為 "管理員標籤"

  # ==========================================================
  # 完整欄位
  # ==========================================================

  Rule: 後置（完整欄位）- 可建立包含所有欄位的標籤

    Example: 建立包含完整欄位的標籤
      When 用戶 "Charlie" 建立標籤：
        | name   | description      | slug        |
        | NextJS | React 全端框架   | nextjs-tag  |
      Then 操作成功
      And 標籤的名稱應為 "NextJS"
      And 標籤的 description 應為 "React 全端框架"
      And 標籤的 slug 應為 "nextjs-tag"
      And 標籤的 taxonomy 應為 "post_tag"
