Feature: 取得文章狀態
  作為用戶
  我想要透過 slug 取得單一文章狀態詳細資訊
  以便了解該狀態的屬性與行為

  # 參考: https://developer.wordpress.org/rest-api/reference/post-statuses/#retrieve-a-status

  # ==========================================================
  # 基本查詢（公開狀態）
  # ==========================================================

  Rule: 後置（查詢）- 可透過 slug 取得公開文章狀態

    Example: 任何人可查看 publish 狀態（無需認證）
      Given 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 未認證用戶查詢文章狀態 "publish"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Published"
      And 查詢結果應包含欄位 "slug" 為 "publish"
      And 查詢結果應包含欄位 "public" 為 true
      And 查詢結果應包含欄位 "queryable" 為 true
      And 查詢結果應包含欄位 "date_floating" 為 false

    Example: 已認證 Subscriber 可查看 publish 狀態
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 用戶 "Bob" 查詢文章狀態 "publish"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Published"

  # ==========================================================
  # 非公開狀態需認證
  # ==========================================================

  Rule: 前置（認證）- 非公開狀態需認證才能查看

    Example: 未認證用戶無法查看 draft 狀態
      Given 系統中有以下文章狀態：
        | slug  | name  | public | queryable | date_floating |
        | draft | Draft | false  | false     | true          |
      When 未認證用戶查詢文章狀態 "draft"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 未認證用戶無法查看 pending 狀態
      Given 系統中有以下文章狀態：
        | slug    | name    | public | queryable | date_floating |
        | pending | Pending | false  | false     | true          |
      When 未認證用戶查詢文章狀態 "pending"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 未認證用戶無法查看 private 狀態
      Given 系統中有以下文章狀態：
        | slug    | name    | public | queryable | date_floating |
        | private | Private | false  | false     | false         |
      When 未認證用戶查詢文章狀態 "private"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 未認證用戶無法查看 future 狀態
      Given 系統中有以下文章狀態：
        | slug   | name      | public | queryable | date_floating |
        | future | Scheduled | false  | false     | false         |
      When 未認證用戶查詢文章狀態 "future"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 未認證用戶無法查看 trash 狀態
      Given 系統中有以下文章狀態：
        | slug  | name  | public | queryable | date_floating |
        | trash | Trash | false  | false     | false         |
      When 未認證用戶查詢文章狀態 "trash"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ----------------------------------------------------------

  Rule: 後置（認證）- 已認證用戶可查看非公開狀態

    Example: Editor 可查看 draft 狀態
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章狀態：
        | slug  | name  | public | queryable | date_floating |
        | draft | Draft | false  | false     | true          |
      When 用戶 "Alice" 查詢文章狀態 "draft"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Draft"
      And 查詢結果應包含欄位 "slug" 為 "draft"
      And 查詢結果應包含欄位 "public" 為 false
      And 查詢結果應包含欄位 "date_floating" 為 true

    Example: Author 可查看 pending 狀態
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章狀態：
        | slug    | name    | public | queryable | date_floating |
        | pending | Pending | false  | false     | true          |
      When 用戶 "Bob" 查詢文章狀態 "pending"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Pending"

    Example: Administrator 可查看 trash 狀態
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章狀態：
        | slug  | name  | public | queryable | date_floating |
        | trash | Trash | false  | false     | false         |
      When 用戶 "Admin" 查詢文章狀態 "trash"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Trash"

  # ==========================================================
  # 文章狀態不存在
  # ==========================================================

  Rule: 前置（存在性）- 文章狀態不存在回傳 404

    Example: 查詢不存在的文章狀態
      When 未認證用戶查詢文章狀態 "nonexistent_status"
      Then 操作失敗
      And 錯誤訊息應為 "status not found"

    Example: 查詢空 slug 的文章狀態
      When 未認證用戶查詢文章狀態 ""
      Then 操作失敗
      And 錯誤訊息應為 "status not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 不包含 edit 限定欄位
      Given 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 未認證用戶查詢文章狀態 "publish"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "public"
      And 查詢結果應包含欄位 "queryable"
      And 查詢結果應包含欄位 "date_floating"
      And 查詢結果不應包含欄位 "private"
      And 查詢結果不應包含欄位 "protected"
      And 查詢結果不應包含欄位 "show_in_list"

  # ----------------------------------------------------------

  Rule: 後置（context）- edit context 回傳所有欄位

    Example: edit context 包含 private、protected、show_in_list 等進階欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 用戶 "Alice" 查詢文章狀態 "publish"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "private"
      And 查詢結果應包含欄位 "protected"
      And 查詢結果應包含欄位 "show_in_list"

    Example: edit context 查看 draft 狀態的所有欄位
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章狀態：
        | slug  | name  | public | queryable | date_floating |
        | draft | Draft | false  | false     | true          |
      When 用戶 "Alice" 查詢文章狀態 "draft"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Draft"
      And 查詢結果應包含欄位 "public" 為 false
      And 查詢結果應包含欄位 "date_floating" 為 true
      And 查詢結果應包含欄位 "private"
      And 查詢結果應包含欄位 "protected"
      And 查詢結果應包含欄位 "show_in_list"

  Rule: 前置（認證）- edit context 需認證

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 未認證用戶查詢文章狀態 "publish"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法使用 edit context
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 用戶 "Bob" 查詢文章狀態 "publish"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Administrator 可使用 edit context
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 用戶 "Admin" 查詢文章狀態 "publish"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "private"

  # ==========================================================
  # 各內建狀態的屬性驗證
  # ==========================================================

  Rule: 後置（屬性）- 各內建狀態回傳正確屬性

    Example: publish 狀態為公開且可查詢
      Given 系統中有以下文章狀態：
        | slug    | name      | public | queryable | date_floating |
        | publish | Published | true   | true      | false         |
      When 未認證用戶查詢文章狀態 "publish"
      Then 操作成功
      And 查詢結果應包含欄位 "public" 為 true
      And 查詢結果應包含欄位 "queryable" 為 true
      And 查詢結果應包含欄位 "date_floating" 為 false

    Example: draft 狀態為非公開且日期浮動
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章狀態：
        | slug  | name  | public | queryable | date_floating |
        | draft | Draft | false  | false     | true          |
      When 用戶 "Alice" 查詢文章狀態 "draft"
      Then 操作成功
      And 查詢結果應包含欄位 "public" 為 false
      And 查詢結果應包含欄位 "queryable" 為 false
      And 查詢結果應包含欄位 "date_floating" 為 true

    Example: future 狀態為非公開且日期不浮動
      Given 用戶 "Alice" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章狀態：
        | slug   | name      | public | queryable | date_floating |
        | future | Scheduled | false  | false     | false         |
      When 用戶 "Alice" 查詢文章狀態 "future"
      Then 操作成功
      And 查詢結果應包含欄位 "public" 為 false
      And 查詢結果應包含欄位 "date_floating" 為 false
