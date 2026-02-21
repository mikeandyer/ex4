Feature: 更新用戶
  作為用戶或系統管理員
  我想要更新用戶的個人資料
  以便修正或更新用戶資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/users/#update-a-user

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新用戶
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 未認證用戶更新用戶 "USER-01"，name 為 "New Name"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 用戶可編輯自己，編輯他人需 Administrator

    Example: 用戶可更新自己的個人資料
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 更新自己的用戶資料，name 為 "Alice Updated"
      Then 操作成功
      And 用戶的 name 應為 "Alice Updated"

    Example: Subscriber 可更新自己的個人資料
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Eve" 更新自己的用戶資料，description 為 "New bio"
      Then 操作成功
      And 用戶的 description 應為 "New bio"

    Example: Administrator 可更新他人的用戶資料
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Admin" 更新用戶 "USER-01"，name 為 "Alice Renamed"
      Then 操作成功
      And 用戶 "USER-01" 的 name 應為 "Alice Renamed"

    Example: 非 Administrator 無法更新他人的用戶資料
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Bob" 更新用戶 "USER-01"，name 為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法更新他人的用戶資料
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Charlie" 更新用戶 "USER-01"，name 為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 用戶必須存在

    Example: 更新不存在的用戶回傳 404
      When 用戶 "Admin" 更新用戶 "NONEXIST"，name 為 "New Name"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  # ==========================================================
  # 基本欄位更新
  # ==========================================================

  Rule: 後置（更新）- 可更新基本欄位

    Example: 更新用戶顯示名稱
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Admin" 更新用戶 "USER-01"，name 為 "Alice Smith"
      Then 操作成功
      And 用戶 "USER-01" 的 name 應為 "Alice Smith"

    Example: 更新用戶 first_name 和 last_name
      Given 系統中有以下用戶：
        | id      | username | name  | first_name | last_name | roles  |
        | USER-01 | alice    | Alice | Ali        | Ce        | author |
      When 用戶 "Admin" 更新用戶 "USER-01"：
        | first_name | last_name |
        | Alice      | Wonder    |
      Then 操作成功
      And 用戶 "USER-01" 的 first_name 應為 "Alice"
      And 用戶 "USER-01" 的 last_name 應為 "Wonder"

    Example: 更新用戶個人簡介
      Given 系統中有以下用戶：
        | id      | username | name  | description | roles  |
        | USER-01 | alice    | Alice | Old bio     | author |
      When 用戶 "Admin" 更新用戶 "USER-01"：
        | description |
        | New bio     |
      Then 操作成功
      And 用戶 "USER-01" 的 description 應為 "New bio"

    Example: 更新用戶網站 URL
      Given 系統中有以下用戶：
        | id      | username | name  | url                | roles  |
        | USER-01 | alice    | Alice | https://old.com    | author |
      When 用戶 "Admin" 更新用戶 "USER-01"：
        | url                |
        | https://new.com    |
      Then 操作成功
      And 用戶 "USER-01" 的 url 應為 "https://new.com"

    Example: 更新用戶暱稱
      Given 系統中有以下用戶：
        | id      | username | name  | nickname | roles  |
        | USER-01 | alice    | Alice | ali      | author |
      When 用戶 "Admin" 更新用戶 "USER-01"：
        | nickname |
        | alicia   |
      Then 操作成功
      And 用戶 "USER-01" 的 nickname 應為 "alicia"

    Example: 更新用戶語系
      Given 系統中有以下用戶：
        | id      | username | name  | locale | roles  |
        | USER-01 | alice    | Alice | en_US  | author |
      When 用戶 "Admin" 更新用戶 "USER-01"：
        | locale |
        | zh_TW  |
      Then 操作成功
      And 用戶 "USER-01" 的 locale 應為 "zh_TW"

  # ==========================================================
  # Email 更新
  # ==========================================================

  Rule: 後置（email）- 可更新 email，但必須唯一

    Example: 更新用戶 email
      Given 系統中有以下用戶：
        | id      | username | name  | email          | roles  |
        | USER-01 | alice    | Alice | alice@test.com | author |
      When 用戶 "Admin" 更新用戶 "USER-01"：
        | email           |
        | newalice@test.com |
      Then 操作成功
      And 用戶 "USER-01" 的 email 應為 "newalice@test.com"

  Rule: 前置（唯一性）- email 不可與其他用戶重複

    Example: 更新 email 為已存在的 email 應失敗
      Given 系統中有以下用戶：
        | id      | username | name  | email          | roles  |
        | USER-01 | alice    | Alice | alice@test.com | author |
        | USER-02 | bob      | Bob   | bob@test.com   | author |
      When 用戶 "Admin" 更新用戶 "USER-01"：
        | email        |
        | bob@test.com |
      Then 操作失敗
      And 錯誤訊息應為 "email already exists"

  # ==========================================================
  # 密碼更新
  # ==========================================================

  Rule: 後置（密碼）- 可更新密碼

    Example: 用戶可更新自己的密碼
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 更新自己的用戶資料，password 為 "newpassword123"
      Then 操作成功

    Example: Administrator 可更新他人的密碼
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Admin" 更新用戶 "USER-01"，password 為 "resetpassword"
      Then 操作成功

  # ==========================================================
  # Username 不可變更
  # ==========================================================

  Rule: 前置（限制）- username 建立後不可變更

    Example: 嘗試變更 username 應失敗
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Admin" 更新用戶 "USER-01"，username 為 "newalice"
      Then 操作失敗
      And 錯誤訊息應為 "username cannot be changed"

  # ==========================================================
  # 角色變更
  # ==========================================================

  Rule: 前置（角色限制）- 僅 Administrator 可變更用戶角色

    Example: Administrator 可變更用戶角色
      Given 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Admin" 更新用戶 "USER-01"，roles 為 ["editor"]
      Then 操作成功
      And 用戶 "USER-01" 的 roles 應包含 "editor"

    Example: Administrator 可將用戶升級為 Administrator
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Admin" 更新用戶 "USER-01"，roles 為 ["administrator"]
      Then 操作成功
      And 用戶 "USER-01" 的 roles 應包含 "administrator"

    Example: 非 Administrator 無法變更自己的角色
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 更新自己的用戶資料，roles 為 ["administrator"]
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: 指定無效角色應失敗
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Admin" 更新用戶 "USER-01"，roles 為 ["invalid_role"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid role"

  # ==========================================================
  # Slug 更新
  # ==========================================================

  Rule: 後置（slug）- 可更新用戶 slug

    Example: 更新用戶 slug
      Given 系統中有以下用戶：
        | id      | username | name  | slug  | roles  |
        | USER-01 | alice    | Alice | alice | author |
      When 用戶 "Admin" 更新用戶 "USER-01"：
        | slug      |
        | new-slug  |
      Then 操作成功
      And 用戶 "USER-01" 的 slug 應為 "new-slug"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新用戶的 meta
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 用戶 "Admin" 更新用戶 "USER-01"，meta 為 {"custom_key": "custom_value"}
      Then 操作成功
      And 用戶 "USER-01" 的 meta 應包含 "custom_key" 為 "custom_value"

  # ==========================================================
  # 透過 /me 端點更新自己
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
