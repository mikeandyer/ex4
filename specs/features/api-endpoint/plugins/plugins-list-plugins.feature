Feature: 外掛列表
  作為系統管理員
  我想要查詢已安裝的外掛列表
  以便管理網站上的所有外掛

  # 參考: https://developer.wordpress.org/rest-api/reference/plugins/#list-plugins

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且為 Administrator

    Example: 未認證用戶無法查詢外掛列表
      When 未認證用戶查詢外掛列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢外掛列表
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 查詢外掛列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法查詢外掛列表
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 查詢外掛列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢外掛列表
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 查詢外掛列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢外掛列表
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 查詢外掛列表
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 返回所有已安裝外掛

    Example: Administrator 查詢外掛列表，返回所有已安裝外掛
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin              | name        | status   | version |
        | akismet/akismet     | Akismet     | active   | 5.3     |
        | hello-dolly/hello   | Hello Dolly | inactive | 1.7.2   |
        | jetpack/jetpack     | Jetpack     | active   | 12.5    |
      When 用戶 "Admin" 查詢外掛列表
      Then 操作成功
      And 查詢結果應包含 3 個外掛

    Example: 查詢結果包含外掛基本資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status | version | author    |
        | akismet/akismet | Akismet | active | 5.3     | Automattic |
      When 用戶 "Admin" 查詢外掛列表
      Then 操作成功
      And 第 1 個外掛的 plugin 應為 "akismet/akismet"
      And 第 1 個外掛的 name 應為 "Akismet"
      And 第 1 個外掛的 status 應為 "active"
      And 第 1 個外掛的 version 應為 "5.3"

  # ==========================================================
  # 依狀態篩選 (status)
  # ==========================================================

  Rule: 後置（篩選）- 支援依狀態篩選外掛

    Example: 篩選已啟用的外掛
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin              | name        | status   |
        | akismet/akismet     | Akismet     | active   |
        | hello-dolly/hello   | Hello Dolly | inactive |
        | jetpack/jetpack     | Jetpack     | active   |
      When 用戶 "Admin" 查詢外掛列表，篩選狀態為 "active"
      Then 操作成功
      And 查詢結果應包含 2 個外掛

    Example: 篩選未啟用的外掛
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin              | name        | status   |
        | akismet/akismet     | Akismet     | active   |
        | hello-dolly/hello   | Hello Dolly | inactive |
        | jetpack/jetpack     | Jetpack     | active   |
      When 用戶 "Admin" 查詢外掛列表，篩選狀態為 "inactive"
      Then 操作成功
      And 查詢結果應包含 1 個外掛
      And 第 1 個外掛的 name 應為 "Hello Dolly"

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援依關鍵字搜尋外掛

    Example: 依關鍵字搜尋外掛
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin              | name        | status   |
        | akismet/akismet     | Akismet     | active   |
        | hello-dolly/hello   | Hello Dolly | inactive |
        | jetpack/jetpack     | Jetpack     | active   |
      When 用戶 "Admin" 查詢外掛列表，搜尋 "Akismet"
      Then 操作成功
      And 查詢結果應包含 1 個外掛
      And 第 1 個外掛的 name 應為 "Akismet"

    Example: 搜尋無結果時返回空陣列
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Admin" 查詢外掛列表，搜尋 "Nonexistent"
      Then 操作成功
      And 查詢結果應包含 0 個外掛

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 後置（context）- 支援不同 context 回應

    Example: edit context 包含完整欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status | version |
        | akismet/akismet | Akismet | active | 5.3     |
      When 用戶 "Admin" 查詢外掛列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 個外掛的 description 應包含 raw 欄位

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Admin" 查詢外掛列表，context 為 "embed"
      Then 操作成功
      And 查詢結果中第 1 個外掛應包含欄位 "plugin"
      And 查詢結果中第 1 個外掛應包含欄位 "status"
      And 查詢結果中第 1 個外掛應包含欄位 "name"
      And 查詢結果中第 1 個外掛不應包含欄位 "description"
      And 查詢結果中第 1 個外掛不應包含欄位 "author"

  # ==========================================================
  # 無已安裝外掛
  # ==========================================================

  Rule: 後置（空結果）- 無已安裝外掛時返回空陣列

    Example: 無已安裝外掛
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中無已安裝外掛
      When 用戶 "Admin" 查詢外掛列表
      Then 操作成功
      And 查詢結果應包含 0 個外掛
