Feature: 建立用戶
  作為系統管理員
  我想要建立新用戶
  以便讓新成員加入網站

  # 參考: https://developer.wordpress.org/rest-api/reference/users/#create-a-user

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立用戶
      When 未認證用戶建立用戶，username 為 "newuser"，email 為 "new@test.com"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可建立用戶

    Example: Editor 無法建立用戶
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立用戶，username 為 "newuser"，email 為 "new@test.com"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立用戶
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立用戶，username 為 "newuser"，email 為 "new@test.com"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立用戶
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立用戶，username 為 "newuser"，email 為 "new@test.com"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立用戶
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Eve" 建立用戶，username 為 "newuser"，email 為 "new@test.com"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證 — 必填欄位
  # ==========================================================

  Rule: 前置（參數）- username、email、password 為必填

    Example: 未提供 username 無法建立用戶
      When 用戶 "Admin" 建立用戶，email 為 "new@test.com"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "username is required"

    Example: 未提供 email 無法建立用戶
      When 用戶 "Admin" 建立用戶，username 為 "newuser"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "email is required"

    Example: 未提供 password 無法建立用戶
      When 用戶 "Admin" 建立用戶，username 為 "newuser"，email 為 "new@test.com"
      Then 操作失敗
      And 錯誤訊息應為 "password is required"

  # ==========================================================
  # 參數驗證 — 唯一性
  # ==========================================================

  Rule: 前置（唯一性）- username 和 email 必須唯一

    Example: username 已存在無法建立用戶
      Given 系統中有以下用戶：
        | id      | username | name  | email          | roles  |
        | USER-01 | alice    | Alice | alice@test.com | author |
      When 用戶 "Admin" 建立用戶，username 為 "alice"，email 為 "new@test.com"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "username already exists"

    Example: email 已存在無法建立用戶
      Given 系統中有以下用戶：
        | id      | username | name  | email          | roles  |
        | USER-01 | alice    | Alice | alice@test.com | author |
      When 用戶 "Admin" 建立用戶，username 為 "newuser"，email 為 "alice@test.com"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "email already exists"

  # ==========================================================
  # 參數驗證 — email 格式
  # ==========================================================

  Rule: 前置（參數）- email 必須為有效格式

    Example: email 格式無效無法建立用戶
      When 用戶 "Admin" 建立用戶，username 為 "newuser"，email 為 "invalid-email"，password 為 "pass1234"
      Then 操作失敗
      And 錯誤訊息應為 "invalid email format"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設角色為 subscriber

    Example: 不指定角色時用戶預設為 subscriber
      When 用戶 "Admin" 建立用戶，username 為 "newuser"，email 為 "new@test.com"，password 為 "pass1234"
      Then 操作成功
      And 用戶的 roles 應包含 "subscriber"
      And 用戶的 id 不為空
      And 用戶的 registered_date 不為空

  # ==========================================================
  # Slug 自動生成
  # ==========================================================

  Rule: 後置（slug）- 自動生成 slug

    Example: 建立用戶時自動從 username 產生 slug
      When 用戶 "Admin" 建立用戶，username 為 "john_doe"，email 為 "john@test.com"，password 為 "pass1234"
      Then 操作成功
      And 用戶的 slug 不為空

    Example: slug 重複時自動加數字後綴
      Given 系統中已有用戶，slug 為 "john"
      When 用戶 "Admin" 建立用戶，username 為 "john"，email 為 "john2@test.com"，password 為 "pass1234"
      Then 操作成功
      And 用戶的 slug 應為 "john-2"

    Example: 可自訂 slug
      When 用戶 "Admin" 建立用戶，username 為 "newuser"，email 為 "new@test.com"，password 為 "pass1234"，slug 為 "custom-slug"
      Then 操作成功
      And 用戶的 slug 應為 "custom-slug"

  # ==========================================================
  # 角色指定
  # ==========================================================

  Rule: 後置（角色）- Administrator 可指定角色

    Example: 建立 Author 角色用戶
      When 用戶 "Admin" 建立用戶，username 為 "newauthor"，email 為 "author@test.com"，password 為 "pass1234"，roles 為 ["author"]
      Then 操作成功
      And 用戶的 roles 應包含 "author"

    Example: 建立 Editor 角色用戶
      When 用戶 "Admin" 建立用戶，username 為 "neweditor"，email 為 "editor@test.com"，password 為 "pass1234"，roles 為 ["editor"]
      Then 操作成功
      And 用戶的 roles 應包含 "editor"

    Example: 建立 Administrator 角色用戶
      When 用戶 "Admin" 建立用戶，username 為 "newadmin"，email 為 "admin2@test.com"，password 為 "pass1234"，roles 為 ["administrator"]
      Then 操作成功
      And 用戶的 roles 應包含 "administrator"

    Example: 指定無效角色應失敗
      When 用戶 "Admin" 建立用戶，username 為 "newuser"，email 為 "new@test.com"，password 為 "pass1234"，roles 為 ["invalid_role"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid role"

  # ==========================================================
  # 完整欄位
  # ==========================================================

  Rule: 後置（完整欄位）- 可建立包含所有欄位的用戶

    Example: 建立包含完整欄位的用戶
      When 用戶 "Admin" 建立用戶：
        | username | email          | password | name     | first_name | last_name | nickname | url                  | description    | locale | roles  |
        | fulluser | full@test.com  | pass1234 | Full User| Full       | User      | Fully    | https://example.com  | A test user.   | en_US  | author |
      Then 操作成功
      And 用戶的 name 應為 "Full User"
      And 用戶的 first_name 應為 "Full"
      And 用戶的 last_name 應為 "User"
      And 用戶的 nickname 應為 "Fully"
      And 用戶的 url 應為 "https://example.com"
      And 用戶的 description 應為 "A test user."
      And 用戶的 locale 應為 "en_US"
      And 用戶的 roles 應包含 "author"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可設定自訂中繼資料

    Example: 建立用戶並設定 meta
      When 用戶 "Admin" 建立用戶，username 為 "metauser"，email 為 "meta@test.com"，password 為 "pass1234"，meta 為 {"custom_field": "custom_value"}
      Then 操作成功
      And 用戶的 meta 應包含 "custom_field" 為 "custom_value"
