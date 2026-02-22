Feature: 取得當前用戶
  作為已認證用戶
  我想要透過 /me 端點取得自己的資料
  以便查看我的個人詳細資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/users/#retrieve-a-user
  # 端點: GET /api/users/me

  # ==========================================================
  # 認證
  # ==========================================================

  Rule: 前置（認證）- /me 端點必須認證

    Example: 未認證用戶無法使用 /me 端點
      When 未認證用戶查詢用戶 "me"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 基本查詢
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

  # ==========================================================
  # 各角色均可使用 /me
  # ==========================================================

  Rule: 後置（角色）- 任何角色的已認證用戶都可使用 /me

    Example: Subscriber 透過 /me 端點取得自己的資料
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Eve" 查詢用戶 "me"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Eve"
      And 查詢結果應包含欄位 "roles"

    Example: Editor 透過 /me 端點取得自己的資料
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢用戶 "me"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Charlie"

    Example: Administrator 透過 /me 端點取得自己的資料
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢用戶 "me"
      Then 操作成功
      And 查詢結果應包含欄位 "name" 為 "Admin"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- 可指定 context 控制回傳欄位

    Example: 用戶可使用 edit context 查看自己的完整資料
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢用戶 "me"，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "email"
      And 查詢結果應包含欄位 "roles"
      And 查詢結果應包含欄位 "capabilities"
      And 查詢結果應包含欄位 "username"
      And 查詢結果應包含欄位 "registered_date"
      And 查詢結果應包含欄位 "locale"
      And 查詢結果應包含欄位 "nickname"
