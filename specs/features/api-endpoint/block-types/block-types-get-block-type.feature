Feature: 取得區塊類型
  作為用戶
  我想要透過 namespace/name 取得單一區塊類型詳細資訊
  以便了解該區塊的屬性定義與支援功能

  # 參考: https://developer.wordpress.org/rest-api/reference/block-types/#retrieve-a-block-type

  # ==========================================================
  # 認證需求
  # ==========================================================

  Rule: 前置（認證）- 取得區塊類型需認證

    Example: 未認證用戶無法查詢區塊類型
      When 未認證用戶查詢區塊類型 "core/paragraph"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 基本查詢（依 namespace/name）
  # ==========================================================

  Rule: 後置（查詢）- 可透過 namespace/name 取得區塊類型

    Example: 查詢 core/paragraph 區塊類型
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | description | category | is_dynamic | api_version | textdomain |
        | core/paragraph | Paragraph | 段落區塊    | text     | false      | 3           | default    |
      When 用戶 "Alice" 查詢區塊類型 "core/paragraph"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "core/paragraph"
      And 查詢結果應包含欄位 "title" 為 "Paragraph"
      And 查詢結果應包含欄位 "description" 不為空
      And 查詢結果應包含欄位 "category" 為 "text"
      And 查詢結果應包含欄位 "is_dynamic" 為 false
      And 查詢結果應包含欄位 "api_version" 為 3
      And 查詢結果應包含欄位 "attributes"
      And 查詢結果應包含欄位 "supports"

    Example: 查詢 core/heading 區塊類型
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name         | title   | category | is_dynamic | api_version |
        | core/heading | Heading | text     | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型 "core/heading"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "core/heading"
      And 查詢結果應包含欄位 "title" 為 "Heading"
      And 查詢結果應包含欄位 "category" 為 "text"

    Example: 查詢 core/image 區塊類型
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name       | title | category | is_dynamic | api_version |
        | core/image | Image | media    | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型 "core/image"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "core/image"
      And 查詢結果應包含欄位 "title" 為 "Image"
      And 查詢結果應包含欄位 "category" 為 "media"

    Example: 查詢動態區塊 core/latest-posts
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name              | title        | category | is_dynamic | api_version |
        | core/latest-posts | Latest Posts | widgets  | true       | 3           |
      When 用戶 "Alice" 查詢區塊類型 "core/latest-posts"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "core/latest-posts"
      And 查詢結果應包含欄位 "is_dynamic" 為 true
      And 查詢結果應包含欄位 "category" 為 "widgets"

  # ==========================================================
  # 依命名空間取得區塊列表
  # ==========================================================

  Rule: 後置（命名空間）- 可透過命名空間取得該命名空間下所有區塊

    Example: 查詢 core 命名空間下所有區塊
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name              | title         | category | is_dynamic |
        | core/paragraph    | Paragraph     | text     | false      |
        | core/heading      | Heading       | text     | false      |
        | core/image        | Image         | media    | false      |
        | myplugin/carousel | Carousel      | media    | true       |
      When 用戶 "Alice" 查詢命名空間 "core" 的區塊類型
      Then 操作成功
      And 查詢結果應包含區塊類型 "core/paragraph"
      And 查詢結果應包含區塊類型 "core/heading"
      And 查詢結果應包含區塊類型 "core/image"
      And 查詢結果不應包含區塊類型 "myplugin/carousel"

    Example: 查詢自訂命名空間下所有區塊
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name              | title         | category | is_dynamic |
        | core/paragraph    | Paragraph     | text     | false      |
        | myplugin/carousel | Carousel      | media    | true       |
        | myplugin/cta      | Call to Action| design   | true       |
      When 用戶 "Alice" 查詢命名空間 "myplugin" 的區塊類型
      Then 操作成功
      And 查詢結果應包含區塊類型 "myplugin/carousel"
      And 查詢結果應包含區塊類型 "myplugin/cta"
      And 查詢結果不應包含區塊類型 "core/paragraph"

  # ==========================================================
  # 區塊類型不存在
  # ==========================================================

  Rule: 前置（存在性）- 區塊類型不存在回傳 404

    Example: 查詢不存在的區塊類型
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      When 用戶 "Alice" 查詢區塊類型 "core/nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "block type not found"

    Example: 查詢不存在命名空間的區塊類型
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      When 用戶 "Alice" 查詢區塊類型 "nonexistent/block"
      Then 操作失敗
      And 錯誤訊息應為 "block type not found"

    Example: 查詢不存在的命名空間
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      When 用戶 "Alice" 查詢命名空間 "nonexistent" 的區塊類型
      Then 操作失敗
      And 錯誤訊息應為 "namespace not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 包含完整基本欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | api_version |
        | core/paragraph | Paragraph | text     | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型 "core/paragraph"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "icon"
      And 查詢結果應包含欄位 "category"
      And 查詢結果應包含欄位 "api_version"
      And 查詢結果應包含欄位 "attributes"
      And 查詢結果應包含欄位 "supports"
      And 查詢結果應包含欄位 "is_dynamic"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "ancestor"
      And 查詢結果應包含欄位 "keywords"
      And 查詢結果應包含欄位 "textdomain"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含 api_version、title 和 name
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | api_version |
        | core/paragraph | Paragraph | text     | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型 "core/paragraph"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "api_version"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "name"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "attributes"
      And 查詢結果不應包含欄位 "supports"
      And 查詢結果不應包含欄位 "category"
      And 查詢結果不應包含欄位 "is_dynamic"

  # ----------------------------------------------------------

  Rule: 後置（context）- edit context 回傳所有欄位

    Example: edit context 包含所有欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | api_version |
        | core/paragraph | Paragraph | text     | false      | 3           |
      When 用戶 "Alice" 查詢區塊類型 "core/paragraph"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "icon"
      And 查詢結果應包含欄位 "attributes"
      And 查詢結果應包含欄位 "provides_context"
      And 查詢結果應包含欄位 "uses_context"
      And 查詢結果應包含欄位 "supports"
      And 查詢結果應包含欄位 "category"
      And 查詢結果應包含欄位 "is_dynamic"
      And 查詢結果應包含欄位 "editor_script_handles"
      And 查詢結果應包含欄位 "script_handles"
      And 查詢結果應包含欄位 "view_script_handles"
      And 查詢結果應包含欄位 "editor_style_handles"
      And 查詢結果應包含欄位 "style_handles"
      And 查詢結果應包含欄位 "styles"
      And 查詢結果應包含欄位 "variations"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "ancestor"
      And 查詢結果應包含欄位 "keywords"
      And 查詢結果應包含欄位 "example"
      And 查詢結果應包含欄位 "textdomain"

  # ==========================================================
  # 屬性定義 (attributes)
  # ==========================================================

  Rule: 後置（屬性）- 回傳區塊的屬性定義

    Example: paragraph 區塊包含 content 屬性
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Alice" 查詢區塊類型 "core/paragraph"
      Then 操作成功
      And 查詢結果應包含欄位 "attributes"
      And 查詢結果的 attributes 應包含 "content"

    Example: heading 區塊包含 level 屬性
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name         | title   | category | is_dynamic |
        | core/heading | Heading | text     | false      |
      When 用戶 "Alice" 查詢區塊類型 "core/heading"
      Then 操作成功
      And 查詢結果應包含欄位 "attributes"
      And 查詢結果的 attributes 應包含 "level"

    Example: image 區塊包含 url 和 alt 屬性
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name       | title | category | is_dynamic |
        | core/image | Image | media    | false      |
      When 用戶 "Alice" 查詢區塊類型 "core/image"
      Then 操作成功
      And 查詢結果應包含欄位 "attributes"
      And 查詢結果的 attributes 應包含 "url"
      And 查詢結果的 attributes 應包含 "alt"

  # ==========================================================
  # 區塊支援 (supports)
  # ==========================================================

  Rule: 後置（supports）- 回傳區塊支援的功能

    Example: paragraph 區塊支援 color 和 typography
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Alice" 查詢區塊類型 "core/paragraph"
      Then 操作成功
      And 查詢結果應包含欄位 "supports"
      And 查詢結果的 supports 應包含 "color"
      And 查詢結果的 supports 應包含 "typography"

    Example: columns 區塊支援 align
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name         | title   | category | is_dynamic |
        | core/columns | Columns | design   | false      |
      When 用戶 "Alice" 查詢區塊類型 "core/columns"
      Then 操作成功
      And 查詢結果應包含欄位 "supports"
      And 查詢結果的 supports 應包含 "align"

  # ==========================================================
  # 區塊變體 (variations)
  # ==========================================================

  Rule: 後置（變體）- 回傳區塊的變體資訊

    Example: embed 區塊包含多種變體
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name       | title | category | is_dynamic |
        | core/embed | Embed | embed    | false      |
      When 用戶 "Alice" 查詢區塊類型 "core/embed"
      Then 操作成功
      And 查詢結果應包含欄位 "variations"
      And 查詢結果的 variations 不應為空

  # ==========================================================
  # 父區塊與祖先區塊限制
  # ==========================================================

  Rule: 後置（父子關係）- 回傳區塊的父子關係限制

    Example: 有父區塊限制的區塊
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name         | title  | category | is_dynamic | parent          |
        | core/column  | Column | design   | false      | ["core/columns"]|
      When 用戶 "Alice" 查詢區塊類型 "core/column"
      Then 操作成功
      And 查詢結果應包含欄位 "parent" 包含 "core/columns"

    Example: 無父區塊限制的區塊
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | parent |
        | core/paragraph | Paragraph | text     | false      |        |
      When 用戶 "Alice" 查詢區塊類型 "core/paragraph"
      Then 操作成功
      And 查詢結果應包含欄位 "parent" 為 null

  # ==========================================================
  # 角色權限
  # ==========================================================

  Rule: 後置（角色）- 不同角色可查詢區塊類型

    Example: Administrator 可查詢區塊類型
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Admin" 查詢區塊類型 "core/paragraph"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "core/paragraph"

    Example: Contributor 可查詢區塊類型
      Given 用戶 "Carol" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Carol" 查詢區塊類型 "core/paragraph"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "core/paragraph"

    Example: Subscriber 可查詢區塊類型
      Given 用戶 "Dave" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic |
        | core/paragraph | Paragraph | text     | false      |
      When 用戶 "Dave" 查詢區塊類型 "core/paragraph"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "core/paragraph"

  # ==========================================================
  # 關鍵字搜尋 (keywords)
  # ==========================================================

  Rule: 後置（關鍵字）- 回傳區塊的搜尋關鍵字

    Example: 區塊包含搜尋關鍵字
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下區塊類型：
        | name           | title     | category | is_dynamic | keywords               |
        | core/paragraph | Paragraph | text     | false      | ["text", "paragraph"]  |
      When 用戶 "Alice" 查詢區塊類型 "core/paragraph"
      Then 操作成功
      And 查詢結果應包含欄位 "keywords"
      And 查詢結果的 keywords 應包含 "text"
