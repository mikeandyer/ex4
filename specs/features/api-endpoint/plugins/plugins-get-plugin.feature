Feature: 取得外掛
  作為系統管理員
  我想要透過外掛識別碼取得單一外掛資訊
  以便查看外掛的詳細狀態和版本

  # 參考: https://developer.wordpress.org/rest-api/reference/plugins/#retrieve-a-plugin

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且為 Administrator

    Example: 未認證用戶無法查詢外掛
      Given 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 未認證用戶查詢外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法查詢外掛
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Frank" 查詢外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法查詢外掛
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Charlie" 查詢外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法查詢外掛
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Alice" 查詢外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過識別碼取得外掛資訊

    Example: Administrator 取得已啟用外掛資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status | version | author     |
        | akismet/akismet | Akismet | active | 5.3     | Automattic |
      When 用戶 "Admin" 查詢外掛 "akismet/akismet"
      Then 操作成功
      And 查詢結果應包含欄位 "plugin" 為 "akismet/akismet"
      And 查詢結果應包含欄位 "name" 為 "Akismet"
      And 查詢結果應包含欄位 "status" 為 "active"
      And 查詢結果應包含欄位 "version" 為 "5.3"
      And 查詢結果應包含欄位 "author" 不為空

    Example: Administrator 取得未啟用外掛資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin            | name        | status   | version |
        | hello-dolly/hello | Hello Dolly | inactive | 1.7.2   |
      When 用戶 "Admin" 查詢外掛 "hello-dolly/hello"
      Then 操作成功
      And 查詢結果應包含欄位 "plugin" 為 "hello-dolly/hello"
      And 查詢結果應包含欄位 "status" 為 "inactive"

  # ==========================================================
  # 不存在的外掛
  # ==========================================================

  Rule: 前置（存在性）- 外掛不存在回傳 404

    Example: 查詢不存在的外掛
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 查詢外掛 "nonexistent/plugin"
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳基本欄位

    Example: view context 回傳標準欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status | version |
        | akismet/akismet | Akismet | active | 5.3     |
      When 用戶 "Admin" 查詢外掛 "akismet/akismet"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "plugin"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "version"
      And 查詢結果應包含欄位 "author"

  Rule: 後置（context）- edit context 回傳所有欄位含 raw

    Example: edit context 包含 description raw 欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status | version |
        | akismet/akismet | Akismet | active | 5.3     |
      When 用戶 "Admin" 查詢外掛 "akismet/akismet"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 description 應包含 raw 欄位
      And 查詢結果應包含欄位 "requires_wp"
      And 查詢結果應包含欄位 "requires_php"
      And 查詢結果應包含欄位 "textdomain"

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Admin" 查詢外掛 "akismet/akismet"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "plugin"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "name"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "author"
      And 查詢結果不應包含欄位 "version"

  # ==========================================================
  # 版本與需求資訊
  # ==========================================================

  Rule: 後置（版本資訊）- 回傳外掛版本需求

    Example: 查詢結果包含版本需求資訊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下外掛：
        | plugin          | name    | status | version | requires_wp | requires_php | network_only |
        | akismet/akismet | Akismet | active | 5.3     | 5.8         | 7.2          | false        |
      When 用戶 "Admin" 查詢外掛 "akismet/akismet"
      Then 操作成功
      And 查詢結果應包含欄位 "requires_wp" 為 "5.8"
      And 查詢結果應包含欄位 "requires_php" 為 "7.2"
      And 查詢結果應包含欄位 "network_only" 為 false
