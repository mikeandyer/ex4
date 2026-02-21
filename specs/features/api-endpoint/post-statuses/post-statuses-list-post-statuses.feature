Feature: 文章狀態列表
  作為用戶
  我想要查詢所有已註冊的文章狀態
  以便了解系統中可用的文章狀態類型

  # 參考: https://developer.wordpress.org/rest-api/reference/post-statuses/#list-statuses

  # ==========================================================
  # 預設行為（未認證）
  # ==========================================================

  Rule: 後置（預設）- 未認證用戶僅返回公開狀態

    Example: 未認證用戶查詢文章狀態列表，僅返回 publish
      Given 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
        | draft   | Draft     | false  | false     | true          |
        | pending | Pending   | false  | false     | true          |
        | private | Private   | false  | false     | false         |
        | future  | Scheduled | false  | false     | false         |
        | trash   | Trash     | false  | false     | false         |
      When 未認證用戶查詢文章狀態列表
      Then 操作成功
      And 查詢結果應包含文章狀態 "publish"
      And 查詢結果不應包含文章狀態 "draft"
      And 查詢結果不應包含文章狀態 "pending"
      And 查詢結果不應包含文章狀態 "private"
      And 查詢結果不應包含文章狀態 "future"
      And 查詢結果不應包含文章狀態 "trash"

    Example: 文章狀態列表以 slug 為 key 的物件格式回傳
      Given 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 未認證用戶查詢文章狀態列表
      Then 操作成功
      And 查詢結果中 "publish" 的 name 應為 "Published"
      And 查詢結果中 "publish" 的 public 應為 true
      And 查詢結果中 "publish" 的 queryable 應為 true
      And 查詢結果中 "publish" 的 date_floating 應為 false

  # ==========================================================
  # 已認證用戶查詢
  # ==========================================================

  Rule: 後置（認證）- 已認證用戶可查看更多狀態

    Example: Editor 可查看所有文章狀態
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
        | draft   | Draft     | false  | false     | true          |
        | pending | Pending   | false  | false     | true          |
        | private | Private   | false  | false     | false         |
        | future  | Scheduled | false  | false     | false         |
        | trash   | Trash     | false  | false     | false         |
      When 用戶 "Alice" 查詢文章狀態列表
      Then 操作成功
      And 查詢結果應包含文章狀態 "publish"
      And 查詢結果應包含文章狀態 "draft"
      And 查詢結果應包含文章狀態 "pending"
      And 查詢結果應包含文章狀態 "private"
      And 查詢結果應包含文章狀態 "future"
      And 查詢結果應包含文章狀態 "trash"

    Example: Author 可查看 publish、draft、pending、future、trash 等狀態
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
        | draft   | Draft     | false  | false     | true          |
        | pending | Pending   | false  | false     | true          |
        | private | Private   | false  | false     | false         |
        | future  | Scheduled | false  | false     | false         |
        | trash   | Trash     | false  | false     | false         |
      When 用戶 "Bob" 查詢文章狀態列表
      Then 操作成功
      And 查詢結果應包含文章狀態 "publish"
      And 查詢結果應包含文章狀態 "draft"
      And 查詢結果應包含文章狀態 "pending"

    Example: Contributor 可查看 publish、draft、pending 等狀態
      Given 用戶 "Carol" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
        | draft   | Draft     | false  | false     | true          |
        | pending | Pending   | false  | false     | true          |
      When 用戶 "Carol" 查詢文章狀態列表
      Then 操作成功
      And 查詢結果應包含文章狀態 "publish"
      And 查詢結果應包含文章狀態 "draft"
      And 查詢結果應包含文章狀態 "pending"

  # ----------------------------------------------------------

    Example: Administrator 可查看所有文章狀態
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
        | draft   | Draft     | false  | false     | true          |
        | pending | Pending   | false  | false     | true          |
        | private | Private   | false  | false     | false         |
        | future  | Scheduled | false  | false     | false         |
        | trash   | Trash     | false  | false     | false         |
      When 用戶 "Admin" 查詢文章狀態列表
      Then 操作成功
      And 查詢結果應包含文章狀態 "publish"
      And 查詢結果應包含文章狀態 "draft"
      And 查詢結果應包含文章狀態 "pending"
      And 查詢結果應包含文章狀態 "private"
      And 查詢結果應包含文章狀態 "future"
      And 查詢結果應包含文章狀態 "trash"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 包含基本欄位但不含 edit 限定欄位
      Given 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 未認證用戶查詢文章狀態列表，context 為 "view"
      Then 操作成功
      And 查詢結果中 "publish" 應包含欄位 "name"
      And 查詢結果中 "publish" 應包含欄位 "slug"
      And 查詢結果中 "publish" 應包含欄位 "public"
      And 查詢結果中 "publish" 應包含欄位 "queryable"
      And 查詢結果中 "publish" 應包含欄位 "date_floating"
      And 查詢結果中 "publish" 不應包含欄位 "private"
      And 查詢結果中 "publish" 不應包含欄位 "protected"
      And 查詢結果中 "publish" 不應包含欄位 "show_in_list"

  # ----------------------------------------------------------

  Rule: 前置（認證）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢文章狀態列表
      When 未認證用戶查詢文章狀態列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可使用 edit context 查詢文章狀態列表
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
        | draft   | Draft     | false  | false     | true          |
      When 用戶 "Alice" 查詢文章狀態列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中 "publish" 應包含欄位 "private"
      And 查詢結果中 "publish" 應包含欄位 "protected"
      And 查詢結果中 "publish" 應包含欄位 "show_in_list"
      And 查詢結果中 "draft" 應包含欄位 "private"
      And 查詢結果中 "draft" 應包含欄位 "protected"
      And 查詢結果中 "draft" 應包含欄位 "show_in_list"

    Example: Administrator 可使用 edit context 查詢文章狀態列表
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 用戶 "Admin" 查詢文章狀態列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中 "publish" 應包含欄位 "private"

  # ==========================================================
  # 日期浮動屬性
  # ==========================================================

  Rule: 後置（屬性）- 正確回傳日期浮動屬性

    Example: draft 和 pending 狀態日期為浮動
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
        | draft   | Draft     | false  | false     | true          |
        | pending | Pending   | false  | false     | true          |
      When 用戶 "Alice" 查詢文章狀態列表
      Then 操作成功
      And 查詢結果中 "publish" 的 date_floating 應為 false
      And 查詢結果中 "draft" 的 date_floating 應為 true
      And 查詢結果中 "pending" 的 date_floating 應為 true
