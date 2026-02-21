Feature: 區塊類型列表
  作為用戶
  我想要查詢所有已註冊的區塊類型
  以便了解系統中可用的區塊

  # 參考: https://developer.wordpress.org/rest-api/reference/block-types/#list-block-types

  # ==========================================================
  # 認證需求
  # ==========================================================

  Rule: 前置（認證）- 區塊類型列表需認證

    Example: 未認證用戶無法查詢區塊類型列表
      When 未認證用戶查詢區塊類型列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 已認證用戶返回所有已註冊區塊類型

    Example: Editor 查詢區塊類型列表，返回所有已註冊區塊
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | api_version |
        | core/paragraph | Paragraph | text     | false      | 3           |
        | core/heading   | Heading   | text     | false      | 3           |
        | core/image     | Image     | media    | false      | 3           |
        | core/button    | Button    | design   | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型列表
      Then 操作成功
      And 查詢結果應包含區塊類型 "core/paragraph"
      And 查詢結果應包含區塊類型 "core/heading"
      And 查詢結果應包含區塊類型 "core/image"
      And 查詢結果應包含區塊類型 "core/button"

    Example: Author 可查詢區塊類型列表
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
        | core/heading   | Heading   | text     | false      |
      When 用戶 "Bob" 查詢區塊類型列表
      Then 操作成功
      And 查詢結果應包含區塊類型 "core/paragraph"
      And 查詢結果應包含區塊類型 "core/heading"

    Example: Contributor 可查詢區塊類型列表
      Given 用戶 "Carol" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Carol" 查詢區塊類型列表
      Then 操作成功
      And 查詢結果應包含區塊類型 "core/paragraph"

  # ==========================================================
  # 依命名空間篩選 (namespace)
  # ==========================================================

  Rule: 後置（篩選）- 支援依命名空間篩選區塊類型

    Example: 依 core 命名空間篩選，僅返回核心區塊
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name              | title        | category | is_dynamic |
        | core/paragraph    | Paragraph    | text     | false      |
        | core/heading      | Heading      | text     | false      |
        | core/image        | Image        | media    | false      |
        | myplugin/carousel | Carousel     | media    | true       |
        | myplugin/cta      | Call to Action| design  | true       |
      When 用戶 "Alice" 查詢區塊類型列表，namespace 為 "core"
      Then 操作成功
      And 查詢結果應包含區塊類型 "core/paragraph"
      And 查詢結果應包含區塊類型 "core/heading"
      And 查詢結果應包含區塊類型 "core/image"
      And 查詢結果不應包含區塊類型 "myplugin/carousel"
      And 查詢結果不應包含區塊類型 "myplugin/cta"

    Example: 依自訂命名空間篩選
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name              | title         | category | is_dynamic |
        | core/paragraph    | Paragraph     | text     | false      |
        | myplugin/carousel | Carousel      | media    | true       |
        | myplugin/cta      | Call to Action| design   | true       |
      When 用戶 "Alice" 查詢區塊類型列表，namespace 為 "myplugin"
      Then 操作成功
      And 查詢結果應包含區塊類型 "myplugin/carousel"
      And 查詢結果應包含區塊類型 "myplugin/cta"
      And 查詢結果不應包含區塊類型 "core/paragraph"

    Example: 篩選不存在的命名空間，返回空結果
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Alice" 查詢區塊類型列表，namespace 為 "nonexistent"
      Then 操作成功
      And 查詢結果應為空

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 包含完整基本欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | api_version |
        | core/paragraph | Paragraph | text     | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型列表，context 為 "view"
      Then 操作成功
      And 查詢結果中第 1 個區塊類型應包含欄位 "name"
      And 查詢結果中第 1 個區塊類型應包含欄位 "title"
      And 查詢結果中第 1 個區塊類型應包含欄位 "description"
      And 查詢結果中第 1 個區塊類型應包含欄位 "icon"
      And 查詢結果中第 1 個區塊類型應包含欄位 "category"
      And 查詢結果中第 1 個區塊類型應包含欄位 "api_version"
      And 查詢結果中第 1 個區塊類型應包含欄位 "attributes"
      And 查詢結果中第 1 個區塊類型應包含欄位 "supports"
      And 查詢結果中第 1 個區塊類型應包含欄位 "is_dynamic"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含 api_version、title 和 name
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | api_version |
        | core/paragraph | Paragraph | text     | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 個區塊類型應包含欄位 "api_version"
      And 查詢結果中第 1 個區塊類型應包含欄位 "title"
      And 查詢結果中第 1 個區塊類型應包含欄位 "name"
      And 查詢結果中第 1 個區塊類型不應包含欄位 "description"
      And 查詢結果中第 1 個區塊類型不應包含欄位 "attributes"
      And 查詢結果中第 1 個區塊類型不應包含欄位 "supports"
      And 查詢結果中第 1 個區塊類型不應包含欄位 "category"

  # ----------------------------------------------------------

  Rule: 後置（context）- edit context 回傳所有欄位

    Example: edit context 包含所有欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | api_version |
        | core/paragraph | Paragraph | text     | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個區塊類型應包含欄位 "name"
      And 查詢結果中第 1 個區塊類型應包含欄位 "title"
      And 查詢結果中第 1 個區塊類型應包含欄位 "description"
      And 查詢結果中第 1 個區塊類型應包含欄位 "attributes"
      And 查詢結果中第 1 個區塊類型應包含欄位 "supports"
      And 查詢結果中第 1 個區塊類型應包含欄位 "styles"
      And 查詢結果中第 1 個區塊類型應包含欄位 "variations"
      And 查詢結果中第 1 個區塊類型應包含欄位 "keywords"

  # ==========================================================
  # 動態區塊與靜態區塊
  # ==========================================================

  Rule: 後置（動態區塊）- 正確標示動態區塊

    Example: 區塊類型列表包含動態和靜態區塊
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name              | title        | category | is_dynamic |
        | core/paragraph    | Paragraph    | text     | false      |
        | core/latest-posts | Latest Posts | widgets  | true       |
        | core/archives     | Archives     | widgets  | true       |
      When 用戶 "Alice" 查詢區塊類型列表
      Then 操作成功
      And 查詢結果中 name 為 "core/paragraph" 的區塊類型 is_dynamic 應為 false
      And 查詢結果中 name 為 "core/latest-posts" 的區塊類型 is_dynamic 應為 true
      And 查詢結果中 name 為 "core/archives" 的區塊類型 is_dynamic 應為 true

  # ==========================================================
  # 區塊分類
  # ==========================================================

  Rule: 後置（分類）- 區塊類型包含正確的分類

    Example: 各類別區塊正確分類
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
        | core/image     | Image     | media    | false      |
        | core/button    | Button    | design   | false      |
        | core/archives  | Archives  | widgets  | true       |
        | core/embed     | Embed     | embed    | false      |
      When 用戶 "Alice" 查詢區塊類型列表
      Then 操作成功
      And 查詢結果中 name 為 "core/paragraph" 的區塊類型 category 應為 "text"
      And 查詢結果中 name 為 "core/image" 的區塊類型 category 應為 "media"
      And 查詢結果中 name 為 "core/button" 的區塊類型 category 應為 "design"
      And 查詢結果中 name 為 "core/archives" 的區塊類型 category 應為 "widgets"
      And 查詢結果中 name 為 "core/embed" 的區塊類型 category 應為 "embed"

  # ==========================================================
  # 角色權限
  # ==========================================================

  Rule: 後置（角色）- 不同角色的查詢結果

    Example: Administrator 可查詢區塊類型列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Admin" 查詢區塊類型列表
      Then 操作成功
      And 查詢結果應包含區塊類型 "core/paragraph"

    Example: Subscriber 可查詢區塊類型列表
      Given 用戶 "Dave" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Dave" 查詢區塊類型列表
      Then 操作成功
      And 查詢結果應包含區塊類型 "core/paragraph"
