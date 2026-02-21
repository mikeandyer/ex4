Feature: 文章類型列表
  作為用戶
  我想要查詢所有已註冊的文章類型
  以便了解系統中可用的內容類型

  # 參考: https://developer.wordpress.org/rest-api/reference/post-types/#list-post-types

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回所有公開文章類型

    Example: 未認證用戶查詢文章類型列表，返回內建公開文章類型
      Given 系統中有以下文章類型：
        | slug       | name       | hierarchical | has_archive | taxonomies                |
        | post       | Posts      | false        | false       | ["category", "post_tag"]  |
        | page       | Pages      | true         | false       | []                        |
        | attachment | Media      | false        | false       | []                        |
      When 未認證用戶查詢文章類型列表
      Then 操作成功
      And 查詢結果應包含文章類型 "post"
      And 查詢結果應包含文章類型 "page"
      And 查詢結果應包含文章類型 "attachment"

    Example: 文章類型列表以 slug 為 key 的物件格式回傳
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive | taxonomies               |
        | post | Posts | false        | false       | ["category", "post_tag"] |
        | page | Pages | true         | false       | []                       |
      When 未認證用戶查詢文章類型列表
      Then 操作成功
      And 查詢結果中 "post" 的 name 應為 "Posts"
      And 查詢結果中 "post" 的 hierarchical 應為 false
      And 查詢結果中 "post" 的 taxonomies 應包含 "category"
      And 查詢結果中 "post" 的 taxonomies 應包含 "post_tag"
      And 查詢結果中 "page" 的 name 應為 "Pages"
      And 查詢結果中 "page" 的 hierarchical 應為 true

  # ----------------------------------------------------------

    Example: 文章類型列表包含自訂文章類型
      Given 系統中有以下文章類型：
        | slug    | name     | hierarchical | has_archive | taxonomies                    |
        | post    | Posts    | false        | false       | ["category", "post_tag"]      |
        | page    | Pages    | true         | false       | []                            |
        | product | Products | false        | true        | ["product_cat", "product_tag"]|
      When 未認證用戶查詢文章類型列表
      Then 操作成功
      And 查詢結果應包含文章類型 "post"
      And 查詢結果應包含文章類型 "page"
      And 查詢結果應包含文章類型 "product"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 包含基本欄位但不含 edit 限定欄位
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive | taxonomies               |
        | post | Posts | false        | false       | ["category", "post_tag"] |
      When 未認證用戶查詢文章類型列表，context 為 "view"
      Then 操作成功
      And 查詢結果中 "post" 應包含欄位 "name"
      And 查詢結果中 "post" 應包含欄位 "slug"
      And 查詢結果中 "post" 應包含欄位 "description"
      And 查詢結果中 "post" 應包含欄位 "hierarchical"
      And 查詢結果中 "post" 應包含欄位 "has_archive"
      And 查詢結果中 "post" 應包含欄位 "taxonomies"
      And 查詢結果中 "post" 應包含欄位 "rest_base"
      And 查詢結果中 "post" 應包含欄位 "rest_namespace"
      And 查詢結果中 "post" 應包含欄位 "icon"
      And 查詢結果中 "post" 不應包含欄位 "viewable"
      And 查詢結果中 "post" 不應包含欄位 "capabilities"
      And 查詢結果中 "post" 不應包含欄位 "supports"
      And 查詢結果中 "post" 不應包含欄位 "labels"
      And 查詢結果中 "post" 不應包含欄位 "visibility"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含 name、slug 和 icon
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 未認證用戶查詢文章類型列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中 "post" 應包含欄位 "name"
      And 查詢結果中 "post" 應包含欄位 "slug"
      And 查詢結果中 "post" 應包含欄位 "icon"
      And 查詢結果中 "post" 不應包含欄位 "description"
      And 查詢結果中 "post" 不應包含欄位 "hierarchical"
      And 查詢結果中 "post" 不應包含欄位 "taxonomies"

  # ----------------------------------------------------------

  Rule: 前置（認證）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢文章類型列表
      When 未認證用戶查詢文章類型列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢文章類型列表
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 用戶 "Alice" 查詢文章類型列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中 "post" 應包含欄位 "viewable"
      And 查詢結果中 "post" 應包含欄位 "capabilities"
      And 查詢結果中 "post" 應包含欄位 "supports"
      And 查詢結果中 "post" 應包含欄位 "labels"
      And 查詢結果中 "post" 應包含欄位 "visibility"

    Example: Administrator 可使用 edit context 查詢文章類型列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
      When 用戶 "Admin" 查詢文章類型列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中 "post" 應包含欄位 "capabilities"

  # ==========================================================
  # 認證用戶查詢
  # ==========================================================

  Rule: 後置（認證）- 已認證用戶可查看公開文章類型

    Example: Subscriber 可查詢文章類型列表（view context）
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive |
        | post | Posts | false        | false       |
        | page | Pages | true         | false       |
      When 用戶 "Bob" 查詢文章類型列表
      Then 操作成功
      And 查詢結果應包含文章類型 "post"
      And 查詢結果應包含文章類型 "page"

    Example: Contributor 可查詢文章類型列表
      Given 用戶 "Carol" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下文章類型：
        | slug       | name  | hierarchical | has_archive |
        | post       | Posts | false        | false       |
        | page       | Pages | true         | false       |
        | attachment | Media | false        | false       |
      When 用戶 "Carol" 查詢文章類型列表
      Then 操作成功
      And 查詢結果應包含文章類型 "post"
      And 查詢結果應包含文章類型 "page"
      And 查詢結果應包含文章類型 "attachment"

  # ==========================================================
  # 分類法關聯
  # ==========================================================

  Rule: 後置（分類法）- 文章類型回應包含關聯的分類法

    Example: post 類型包含 category 和 post_tag 分類法
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive | taxonomies               |
        | post | Posts | false        | false       | ["category", "post_tag"] |
      When 未認證用戶查詢文章類型列表
      Then 操作成功
      And 查詢結果中 "post" 的 taxonomies 應包含 "category"
      And 查詢結果中 "post" 的 taxonomies 應包含 "post_tag"

    Example: page 類型預設不關聯分類法
      Given 系統中有以下文章類型：
        | slug | name  | hierarchical | has_archive | taxonomies |
        | page | Pages | true         | false       | []         |
      When 未認證用戶查詢文章類型列表
      Then 操作成功
      And 查詢結果中 "page" 的 taxonomies 應為空陣列
