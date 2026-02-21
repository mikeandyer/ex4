Feature: 分類法列表
  作為用戶
  我想要查詢所有已註冊的分類法
  以便了解系統中可用的分類法類型

  # 參考: https://developer.wordpress.org/rest-api/reference/taxonomies/#list-taxonomies

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回所有公開分類法

    Example: 未認證用戶查詢分類法列表，返回內建公開分類法
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    | rest_base  |
        | category | Categories | true         | ["post"] | categories |
        | post_tag | Tags       | false        | ["post"] | tags       |
      When 未認證用戶查詢分類法列表
      Then 操作成功
      And 查詢結果應包含分類法 "category"
      And 查詢結果應包含分類法 "post_tag"

    Example: 分類法列表以 slug 為 key 的物件格式回傳
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
        | post_tag | Tags       | false        | ["post"] |
      When 未認證用戶查詢分類法列表
      Then 操作成功
      And 查詢結果中 "category" 的 name 應為 "Categories"
      And 查詢結果中 "category" 的 hierarchical 應為 true
      And 查詢結果中 "post_tag" 的 name 應為 "Tags"
      And 查詢結果中 "post_tag" 的 hierarchical 應為 false

  # ==========================================================
  # 依文章類型篩選 (type)
  # ==========================================================

  Rule: 後置（篩選）- 支援依文章類型篩選分類法

    Example: 依文章類型 post 篩選，返回 category 和 post_tag
      Given 系統中有以下分類法：
        | slug       | name       | hierarchical | types           |
        | category   | Categories | true         | ["post"]        |
        | post_tag   | Tags       | false        | ["post"]        |
        | nav_menu   | Nav Menus  | true         | ["nav_menu_item"] |
      When 未認證用戶查詢分類法列表，type 為 "post"
      Then 操作成功
      And 查詢結果應包含分類法 "category"
      And 查詢結果應包含分類法 "post_tag"
      And 查詢結果不應包含分類法 "nav_menu"

    Example: 依文章類型 page 篩選，無關聯分類法時返回空結果
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
        | post_tag | Tags       | false        | ["post"] |
      When 未認證用戶查詢分類法列表，type 為 "page"
      Then 操作成功
      And 查詢結果應為空

  # ----------------------------------------------------------

    Example: 自訂文章類型有專屬分類法
      Given 系統中有以下分類法：
        | slug         | name         | hierarchical | types             |
        | category     | Categories   | true         | ["post"]          |
        | post_tag     | Tags         | false        | ["post"]          |
        | product_cat  | Product Cats | true         | ["product"]       |
        | product_tag  | Product Tags | false        | ["product"]       |
      When 未認證用戶查詢分類法列表，type 為 "product"
      Then 操作成功
      And 查詢結果應包含分類法 "product_cat"
      And 查詢結果應包含分類法 "product_tag"
      And 查詢結果不應包含分類法 "category"
      And 查詢結果不應包含分類法 "post_tag"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 包含基本欄位但不含 edit 限定欄位
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 未認證用戶查詢分類法列表，context 為 "view"
      Then 操作成功
      And 查詢結果中 "category" 應包含欄位 "name"
      And 查詢結果中 "category" 應包含欄位 "slug"
      And 查詢結果中 "category" 應包含欄位 "description"
      And 查詢結果中 "category" 應包含欄位 "hierarchical"
      And 查詢結果中 "category" 應包含欄位 "types"
      And 查詢結果中 "category" 應包含欄位 "rest_base"
      And 查詢結果中 "category" 應包含欄位 "rest_namespace"
      And 查詢結果中 "category" 不應包含欄位 "capabilities"
      And 查詢結果中 "category" 不應包含欄位 "labels"
      And 查詢結果中 "category" 不應包含欄位 "show_cloud"
      And 查詢結果中 "category" 不應包含欄位 "visibility"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含 name 和 slug
      Given 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 未認證用戶查詢分類法列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中 "category" 應包含欄位 "name"
      And 查詢結果中 "category" 應包含欄位 "slug"
      And 查詢結果中 "category" 不應包含欄位 "description"
      And 查詢結果中 "category" 不應包含欄位 "hierarchical"

  # ----------------------------------------------------------

  Rule: 前置（認證）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢分類法列表
      When 未認證用戶查詢分類法列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢分類法列表
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 用戶 "Alice" 查詢分類法列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中 "category" 應包含欄位 "capabilities"
      And 查詢結果中 "category" 應包含欄位 "labels"
      And 查詢結果中 "category" 應包含欄位 "show_cloud"
      And 查詢結果中 "category" 應包含欄位 "visibility"

    Example: Administrator 可使用 edit context 查詢分類法列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
      When 用戶 "Admin" 查詢分類法列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中 "category" 應包含欄位 "capabilities"

  # ==========================================================
  # 認證用戶查詢
  # ==========================================================

  Rule: 後置（認證）- 已認證用戶可查看公開分類法

    Example: Subscriber 可查詢分類法列表（view context）
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
        | post_tag | Tags       | false        | ["post"] |
      When 用戶 "Bob" 查詢分類法列表
      Then 操作成功
      And 查詢結果應包含分類法 "category"
      And 查詢結果應包含分類法 "post_tag"

    Example: Author 可查詢分類法列表並篩選文章類型
      Given 用戶 "Carol" 認證成功，角色為 "AUTHOR"
      And 系統中有以下分類法：
        | slug     | name       | hierarchical | types    |
        | category | Categories | true         | ["post"] |
        | post_tag | Tags       | false        | ["post"] |
      When 用戶 "Carol" 查詢分類法列表，type 為 "post"
      Then 操作成功
      And 查詢結果應包含分類法 "category"
      And 查詢結果應包含分類法 "post_tag"
