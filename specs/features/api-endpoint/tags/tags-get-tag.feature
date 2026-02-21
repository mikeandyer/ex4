Feature: 取得標籤
  作為用戶
  我想要透過 ID 取得單一標籤
  以便查看標籤詳細資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/tags/#retrieve-a-tag

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得標籤

    Example: 任何人可查看標籤（無需認證）
      Given 系統中有以下標籤：
        | id     | name   | slug   | description    | count |
        | TAG-01 | NextJS | nextjs | React 全端框架 | 5     |
      When 未認證用戶查詢標籤 "TAG-01"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "NextJS"
      And 查詢結果應包含欄位 "slug" 為 "nextjs"
      And 查詢結果應包含欄位 "description" 為 "React 全端框架"
      And 查詢結果應包含欄位 "taxonomy" 為 "post_tag"
      And 查詢結果應包含欄位 "count" 為 5
      And 查詢結果應包含欄位 "link" 不為空

    Example: 已認證用戶可查看標籤
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Bob" 查詢標籤 "TAG-01"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "NextJS"

  Rule: 前置（存在性）- 標籤不存在回傳 404

    Example: 查詢不存在的標籤
      When 未認證用戶查詢標籤 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "tag not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳標準欄位

    Example: view context 回傳標準欄位
      Given 系統中有以下標籤：
        | id     | name   | slug   | description    |
        | TAG-01 | NextJS | nextjs | React 全端框架 |
      When 未認證用戶查詢標籤 "TAG-01"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "taxonomy"
      And 查詢結果應包含欄位 "count"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "meta"

  Rule: 後置（context）- edit context 回傳所有欄位

    Example: edit context 包含完整欄位
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下標籤：
        | id     | name   | slug   | description    |
        | TAG-01 | NextJS | nextjs | React 全端框架 |
      When 用戶 "Charlie" 查詢標籤 "TAG-01"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"

  Rule: 前置（context）- edit context 需認證且有 manage_categories 能力

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 未認證用戶查詢標籤 "TAG-01"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Author 無法使用 edit context 查看標籤
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Alice" 查詢標籤 "TAG-01"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 未認證用戶查詢標籤 "TAG-01"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "taxonomy"
      And 查詢結果應包含欄位 "link"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "count"
      And 查詢結果不應包含欄位 "meta"
