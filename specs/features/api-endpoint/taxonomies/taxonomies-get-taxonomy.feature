Feature: 取得分類法
  作為用戶
  我想要透過 slug 取得單一分類法詳細資訊
  以便了解該分類法的屬性與設定

  # 參考: https://developer.wordpress.org/rest-api/reference/taxonomies/#retrieve-a-taxonomy

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 slug 取得分類法

    Example: 任何人可查看 category 分類法（無需認證）
      Given 系統中有以下分類法：
        | slug     | name       | description              | hierarchical | types    | rest_base  | rest_namespace |
        | category | Categories | 文章的階層式分類法       | true         | ["post"] | categories | wp/v2         |
      When 未認證用戶查詢分類法 "category"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Categories"
      And 查詢結果應包含欄位 "slug" 為 "category"
      And 查詢結果應包含欄位 "description" 不為空
      And 查詢結果應包含欄位 "hierarchical" 為 true
      And 查詢結果應包含欄位 "types" 包含 "post"
      And 查詢結果應包含欄位 "rest_base" 為 "categories"
      And 查詢結果應包含欄位 "rest_namespace" 為 "wp/v2"

    Example: 任何人可查看 post_tag 分類法（無需認證）
      Given 系統中有以下分類法：
        | slug     | name | description          | hierarchical | types    | rest_base |
        | post_tag | Tags | 文章的非階層式標籤   | false        | ["post"] | tags      |
      When 未認證用戶查詢分類法 "post_tag"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Tags"
      And 查詢結果應包含欄位 "slug" 為 "post_tag"
      And 查詢結果應包含欄位 "hierarchical" 為 false

    Example: 已認證用戶可查看分類法
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 用戶 "Bob" 查詢分類法 "category"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Categories"

  # ==========================================================
  # 分類法不存在
  # ==========================================================

  Rule: 前置（存在性）- 分類法不存在回傳 404

    Example: 查詢不存在的分類法
      When 未認證用戶查詢分類法 "nonexistent_taxonomy"
      Then 操作失敗
      And 錯誤訊息應為 "taxonomy not found"

    Example: 查詢空 slug 的分類法
      When 未認證用戶查詢分類法 ""
      Then 操作失敗
      And 錯誤訊息應為 "taxonomy not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 不包含 edit 限定欄位
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 未認證用戶查詢分類法 "category"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "hierarchical"
      And 查詢結果應包含欄位 "types"
      And 查詢結果應包含欄位 "rest_base"
      And 查詢結果應包含欄位 "rest_namespace"
      And 查詢結果不應包含欄位 "capabilities"
      And 查詢結果不應包含欄位 "labels"
      And 查詢結果不應包含欄位 "show_cloud"
      And 查詢結果不應包含欄位 "visibility"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 未認證用戶查詢分類法 "category"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "hierarchical"
      And 查詢結果不應包含欄位 "types"

  # ----------------------------------------------------------

  Rule: 後置（context）- edit context 回傳所有欄位

    Example: edit context 包含 capabilities、labels 等進階欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 用戶 "Alice" 查詢分類法 "category"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "capabilities"
      And 查詢結果應包含欄位 "labels"
      And 查詢結果應包含欄位 "show_cloud"
      And 查詢結果應包含欄位 "visibility"

  Rule: 前置（認證）- edit context 需認證

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 未認證用戶查詢分類法 "category"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法使用 edit context
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 用戶 "Bob" 查詢分類法 "category"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Administrator 可使用 edit context
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 用戶 "Admin" 查詢分類法 "category"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "capabilities"

  # ==========================================================
  # 自訂分類法
  # ==========================================================

  Rule: 後置（查詢）- 支援查詢自訂分類法

    Example: 查詢自訂分類法
      Given 系統中有以下分類法：
        | slug        | name         | hierarchical | types       | rest_base    |
        | product_cat | Product Cats | true         | ["product"] | product-cats |
      When 未認證用戶查詢分類法 "product_cat"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Product Cats"
      And 查詢結果應包含欄位 "hierarchical" 為 true
      And 查詢結果應包含欄位 "types" 包含 "product"
      And 查詢結果應包含欄位 "rest_base" 為 "product-cats"

  # ==========================================================
  # 階層式屬性
  # ==========================================================

  Rule: 後置（屬性）- 正確回傳階層式屬性

    Example: category 為階層式分類法
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 未認證用戶查詢分類法 "category"
      Then 操作成功
      And 查詢結果應包含欄位 "hierarchical" 為 true

    Example: post_tag 為非階層式分類法
      Given 系統中有以下分類法：
        | slug     | name | hierarchical | types    |
        | post_tag | Tags | false        | ["post"] |
      When 未認證用戶查詢分類法 "post_tag"
      Then 操作成功
      And 查詢結果應包含欄位 "hierarchical" 為 false
