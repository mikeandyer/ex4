Feature: 取得文章類型
  作為用戶
  我想要透過 slug 取得單一文章類型詳細資訊
  以便了解該文章類型的屬性與功能支援

  # 參考: https://developer.wordpress.org/rest-api/reference/post-types/#retrieve-a-type

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 slug 取得文章類型

    Example: 任何人可查看 post 文章類型（無需認證）
      Given 系統中有以下文章類型：
        | slug | name  | description | hierarchical | has_archive | taxonomies               | rest_base | rest_namespace | icon              |
        | post | Posts | 標準文章    | false        | false       | ["category", "post_tag"] | posts     | wp/v2          | dashicons-admin-post |
      When 未認證用戶查詢文章類型 "post"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Posts"
      And 查詢結果應包含欄位 "slug" 為 "post"
      And 查詢結果應包含欄位 "description" 不為空
      And 查詢結果應包含欄位 "hierarchical" 為 false
      And 查詢結果應包含欄位 "has_archive" 為 false
      And 查詢結果應包含欄位 "taxonomies" 包含 "category"
      And 查詢結果應包含欄位 "taxonomies" 包含 "post_tag"
      And 查詢結果應包含欄位 "rest_base" 為 "posts"
      And 查詢結果應包含欄位 "rest_namespace" 為 "wp/v2"

    Example: 任何人可查看 page 文章類型（無需認證）
      Given 系統中有以下文章類型：
        | slug | name  | description | hierarchical | has_archive | taxonomies | rest_base |
        | page | Pages | 靜態頁面    | true         | false       | []         | pages     |
      When 未認證用戶查詢文章類型 "page"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Pages"
      And 查詢結果應包含欄位 "slug" 為 "page"
      And 查詢結果應包含欄位 "hierarchical" 為 true
      And 查詢結果應包含欄位 "taxonomies" 為空陣列

    Example: 任何人可查看 attachment 文章類型（無需認證）
      Given 系統中有以下文章類型：
        | slug       | name  | description | hierarchical | has_archive | rest_base |
        | attachment | Media | 附件媒體    | false        | false       | media     |
      When 未認證用戶查詢文章類型 "attachment"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Media"
      And 查詢結果應包含欄位 "slug" 為 "attachment"
      And 查詢結果應包含欄位 "hierarchical" 為 false

    Example: 已認證用戶可查看文章類型
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 用戶 "Bob" 查詢文章類型 "post"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Posts"

  # ==========================================================
  # 文章類型不存在
  # ==========================================================

  Rule: 前置（存在性）- 文章類型不存在回傳 404

    Example: 查詢不存在的文章類型
      When 未認證用戶查詢文章類型 "nonexistent_type"
      Then 操作失敗
      And 錯誤訊息應為 "type not found"

    Example: 查詢空 slug 的文章類型
      When 未認證用戶查詢文章類型 ""
      Then 操作失敗
      And 錯誤訊息應為 "type not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 不包含 edit 限定欄位
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 未認證用戶查詢文章類型 "post"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "hierarchical"
      And 查詢結果應包含欄位 "has_archive"
      And 查詢結果應包含欄位 "taxonomies"
      And 查詢結果應包含欄位 "rest_base"
      And 查詢結果應包含欄位 "rest_namespace"
      And 查詢結果應包含欄位 "icon"
      And 查詢結果不應包含欄位 "viewable"
      And 查詢結果不應包含欄位 "capabilities"
      And 查詢結果不應包含欄位 "supports"
      And 查詢結果不應包含欄位 "labels"
      And 查詢結果不應包含欄位 "visibility"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 未認證用戶查詢文章類型 "post"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "icon"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "hierarchical"
      And 查詢結果不應包含欄位 "taxonomies"
      And 查詢結果不應包含欄位 "has_archive"

  # ----------------------------------------------------------

  Rule: 後置（context）- edit context 回傳所有欄位

    Example: edit context 包含 supports、capabilities 等進階欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 用戶 "Alice" 查詢文章類型 "post"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "viewable"
      And 查詢結果應包含欄位 "capabilities"
      And 查詢結果應包含欄位 "supports"
      And 查詢結果應包含欄位 "labels"
      And 查詢結果應包含欄位 "visibility"

  Rule: 前置（認證）- edit context 需認證

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 未認證用戶查詢文章類型 "post"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法使用 edit context
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 用戶 "Bob" 查詢文章類型 "post"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Administrator 可使用 edit context
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 用戶 "Admin" 查詢文章類型 "post"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "capabilities"
      And 查詢結果應包含欄位 "supports"

  # ==========================================================
  # 階層式屬性
  # ==========================================================

  Rule: 後置（屬性）- 正確回傳階層式屬性

    Example: post 為非階層式文章類型
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 未認證用戶查詢文章類型 "post"
      Then 操作成功
      And 查詢結果應包含欄位 "hierarchical" 為 false

    Example: page 為階層式文章類型
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | page | Pages | true         | false       |
      When 未認證用戶查詢文章類型 "page"
      Then 操作成功
      And 查詢結果應包含欄位 "hierarchical" 為 true

  # ==========================================================
  # 功能支援 (supports)
  # ==========================================================

  Rule: 後置（supports）- edit context 回傳文章類型支援的功能

    Example: post 類型支援 title、editor、excerpt、thumbnail
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 用戶 "Alice" 查詢文章類型 "post"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 supports 應包含 "title"
      And 查詢結果的 supports 應包含 "editor"
      And 查詢結果的 supports 應包含 "thumbnail"

    Example: page 類型支援 title、editor、page-attributes
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | page | Pages | true         | false       |
      When 用戶 "Alice" 查詢文章類型 "page"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 supports 應包含 "title"
      And 查詢結果的 supports 應包含 "editor"

  # ==========================================================
  # 自訂文章類型
  # ==========================================================

  Rule: 後置（查詢）- 支援查詢自訂文章類型

    Example: 查詢自訂文章類型
      Given 系統中有以下文章類型：
        | slug    | name     | hierarchical | has_archive | taxonomies                     | rest_base |
        | product | Products | false        | true        | ["product_cat", "product_tag"] | products  |
      When 未認證用戶查詢文章類型 "product"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Products"
      And 查詢結果應包含欄位 "hierarchical" 為 false
      And 查詢結果應包含欄位 "has_archive" 為 true
      And 查詢結果應包含欄位 "taxonomies" 包含 "product_cat"
      And 查詢結果應包含欄位 "taxonomies" 包含 "product_tag"
      And 查詢結果應包含欄位 "rest_base" 為 "products"

  # ==========================================================
  # 彙整頁面 (has_archive)
  # ==========================================================

  Rule: 後置（屬性）- 正確回傳彙整頁面設定

    Example: post 類型無彙整頁面
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 未認證用戶查詢文章類型 "post"
      Then 操作成功
      And 查詢結果應包含欄位 "has_archive" 為 false

    Example: 自訂類型有彙整頁面
      Given 系統中有以下文章類型：
        | slug    | name     | hierarchical | has_archive |
        | product | Products | false        | true        |
      When 未認證用戶查詢文章類型 "product"
      Then 操作成功
      And 查詢結果應包含欄位 "has_archive" 為 true
