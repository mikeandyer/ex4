Feature: 更新當前用戶
  作為已認證用戶
  我想要透過 /me 端點更新自己的個人資料
  以便修正或更新我的資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/users/#update-a-user
  # 端點: POST /api/users/me

  # ==========================================================
  # 認證
  # ==========================================================

  Rule: 前置（認證）- /me 端點必須認證

    Example: 未認證用戶無法透過 /me 端點更新
      When 未認證用戶透過 /me 端點更新用戶資料，name 為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（/me）- 可透過 /me 端點更新自己的資料

    Example: 用戶透過 /me 端點更新自己的名稱
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 透過 /me 端點更新用戶資料，name 為 "Alice Updated"
      Then 操作成功
      And 用戶的 name 應為 "Alice Updated"

    Example: 用戶透過 /me 端點更新自己的簡介和網站
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 透過 /me 端點更新用戶資料：
        | description      | url                  |
        | Updated bio      | https://newsite.com  |
      Then 操作成功
      And 用戶的 description 應為 "Updated bio"
      And 用戶的 url 應為 "https://newsite.com"

  # ==========================================================
  # 各角色均可使用 /me 更新自己
  # ==========================================================

  Rule: 後置（角色）- 任何角色都可透過 /me 更新自己

    Example: Subscriber 透過 /me 端點更新自己的簡介
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Eve" 透過 /me 端點更新用戶資料，description 為 "New bio"
      Then 操作成功
      And 用戶的 description 應為 "New bio"

    Example: Editor 透過 /me 端點更新自己的名稱
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 透過 /me 端點更新用戶資料，name 為 "Charlie Updated"
      Then 操作成功
      And 用戶的 name 應為 "Charlie Updated"

  # ==========================================================
  # 密碼更新
  # ==========================================================

  Rule: 後置（密碼）- 可透過 /me 端點更新密碼

    Example: 用戶透過 /me 端點更新自己的密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 透過 /me 端點更新用戶資料，password 為 "newpassword123"
      Then 操作成功

  # ==========================================================
  # 角色變更限制
  # ==========================================================

  Rule: 前置（角色限制）- 非 Administrator 無法透過 /me 變更自己的角色

    Example: Author 無法透過 /me 端點提升自己的角色
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 透過 /me 端點更新用戶資料，roles 為 ["administrator"]
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"
