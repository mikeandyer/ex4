Feature: 取得用戶
  作為用戶
  我想要透過 ID 或 /me 端點取得單一用戶資料
  以便查看用戶的詳細資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/users/#retrieve-a-user

  # ==========================================================
  # 基本查詢 — 公開用戶
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得有已發布文章的用戶

    Example: 任何人可查看有已發布文章的用戶（無需認證）
      Given 系統中有以下用戶：
        | id      | username | name  | url                 | description  | slug  | roles  |
        | USER-01 | alice    | Alice | https://alice.com   | Alice's bio  | alice | author |
      And 用戶 "USER-01" 有已發布文章
      When 未認證用戶查詢用戶 "USER-01"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name" 為 "Alice"
      And 查詢結果應包含欄位 "url" 為 "https://alice.com"
      And 查詢結果應包含欄位 "description" 為 "Alice's bio"
      And 查詢結果應包含欄位 "slug" 為 "alice"
      And 查詢結果應包含欄位 "link" 不為空
      And 查詢結果應包含欄位 "avatar_urls" 不為空

    Example: 已認證用戶可查看有已發布文章的用戶
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有已發布文章
      When 用戶 "Bob" 查詢用戶 "USER-01"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Alice"

  # ==========================================================
  # 無已發布文章的用戶
  # ==========================================================

  Rule: 前置（權限）- 無已發布文章的用戶需 list_users 能力才能查看

    Example: 未認證用戶無法查看無已發布文章的用戶
      Given 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      And 用戶 "USER-01" 無已發布文章
      When 未認證用戶查詢用戶 "USER-01"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

    Example: 非 Administrator 無法查看無已發布文章的用戶
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles      |
        | USER-02 | charlie  | Charlie | subscriber |
      And 用戶 "USER-02" 無已發布文章
      When 用戶 "Bob" 查詢用戶 "USER-02"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

    Example: Administrator 可查看無已發布文章的用戶
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name    | roles      |
        | USER-02 | charlie  | Charlie | subscriber |
      And 用戶 "USER-02" 無已發布文章
      When 用戶 "Admin" 查詢用戶 "USER-02"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Charlie"

  # ==========================================================
  # 不存在的用戶
  # ==========================================================

  Rule: 前置（存在性）- 用戶不存在回傳 404

    Example: 查詢不存在的用戶
      When 未認證用戶查詢用戶 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  # ==========================================================
  # /me 端點
  # ==========================================================

  Rule: 後置（/me）- 可透過 /me 端點取得當前登入用戶

    Example: 已認證用戶透過 /me 端點取得自己的資料
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢用戶 "me"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Alice"

    Example: /me 端點回傳完整欄位（含 edit context 等級資訊）
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢用戶 "me"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "email"
      And 查詢結果應包含欄位 "roles"
      And 查詢結果應包含欄位 "capabilities"

  Rule: 前置（認證）- /me 端點必須認證

    Example: 未認證用戶無法使用 /me 端點
      When 未認證用戶查詢用戶 "me"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳公開欄位，隱藏敏感資訊

    Example: view context 不包含 email、roles 等敏感欄位
      Given 系統中有以下用戶：
        | id      | username | name  | email          | roles  |
        | USER-01 | alice    | Alice | alice@test.com | author |
      And 用戶 "USER-01" 有已發布文章
      When 未認證用戶查詢用戶 "USER-01"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "avatar_urls"
      And 查詢結果不應包含欄位 "email"
      And 查詢結果不應包含欄位 "roles"
      And 查詢結果不應包含欄位 "username"
      And 查詢結果不應包含欄位 "registered_date"
      And 查詢結果不應包含欄位 "capabilities"
      And 查詢結果不應包含欄位 "password"

  Rule: 後置（context）- edit context 回傳所有欄位

    Example: Administrator 使用 edit context 可看到所有欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下用戶：
        | id      | username | name  | email          | roles  | first_name | last_name |
        | USER-01 | alice    | Alice | alice@test.com | author | Ali        | Ce        |
      When 用戶 "Admin" 查詢用戶 "USER-01"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "username" 為 "alice"
      And 查詢結果應包含欄位 "email" 為 "alice@test.com"
      And 查詢結果應包含欄位 "first_name" 為 "Ali"
      And 查詢結果應包含欄位 "last_name" 為 "Ce"
      And 查詢結果應包含欄位 "roles"
      And 查詢結果應包含欄位 "capabilities"
      And 查詢結果應包含欄位 "extra_capabilities"
      And 查詢結果應包含欄位 "registered_date"
      And 查詢結果應包含欄位 "locale"
      And 查詢結果應包含欄位 "nickname"

    Example: 用戶可使用 edit context 查看自己的資料
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢用戶 "me"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "email"
      And 查詢結果應包含欄位 "roles"
      And 查詢結果應包含欄位 "capabilities"

  Rule: 前置（context）- edit context 查看他人需 edit_users 能力

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有已發布文章
      When 未認證用戶查詢用戶 "USER-01"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 非 Administrator 無法使用 edit context 查看他人
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有已發布文章
      When 用戶 "Bob" 查詢用戶 "USER-01"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有已發布文章
      When 未認證用戶查詢用戶 "USER-01"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "avatar_urls"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "email"
      And 查詢結果不應包含欄位 "roles"

  # ==========================================================
  # Avatar URLs
  # ==========================================================

  Rule: 後置（avatar）- 回應中包含 avatar_urls 對象

    Example: 用戶回應包含多種尺寸的 avatar URL
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      And 用戶 "USER-01" 有已發布文章
      When 未認證用戶查詢用戶 "USER-01"
      Then 操作成功
      And 查詢結果的 avatar_urls 應包含 "24"
      And 查詢結果的 avatar_urls 應包含 "48"
      And 查詢結果的 avatar_urls 應包含 "96"
