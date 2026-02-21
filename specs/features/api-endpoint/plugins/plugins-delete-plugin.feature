Feature: 刪除外掛
  作為系統管理員
  我想要刪除不需要的外掛
  以便清理網站並減少安全風險

  # 參考: https://developer.wordpress.org/rest-api/reference/plugins/#delete-a-plugin

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除外掛
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 未認證用戶刪除外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可刪除外掛

    Example: Editor 無法刪除外掛
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Charlie" 刪除外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除外掛
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Alice" 刪除外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除外掛
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Frank" 刪除外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 外掛必須存在

    Example: 刪除不存在的外掛回傳 404
      When 用戶 "Admin" 刪除外掛 "nonexistent/plugin"
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found"

  # ==========================================================
  # 必須先停用
  # ==========================================================

  Rule: 前置（狀態）- 外掛必須為 inactive 才能刪除

    Example: 無法刪除 active 的外掛
      Given 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Admin" 刪除外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "plugin must be deactivated before deleting"

  # ==========================================================
  # 成功刪除
  # ==========================================================

  Rule: 後置（刪除）- 成功刪除 inactive 外掛

    Example: 刪除 inactive 外掛
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Admin" 刪除外掛 "akismet/akismet"
      Then 操作成功
      And 系統中應不存在外掛 "akismet/akismet"

    Example: 刪除後回傳被刪除的外掛資訊
      Given 系統中有以下外掛：
        | plugin          | name    | status   | version |
        | akismet/akismet | Akismet | inactive | 5.3     |
      When 用戶 "Admin" 刪除外掛 "akismet/akismet"
      Then 操作成功
      And 查詢結果應包含欄位 "plugin" 為 "akismet/akismet"
      And 查詢結果應包含欄位 "deleted" 為 true

    Example: 刪除後再查詢應回傳 404
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Admin" 刪除外掛 "akismet/akismet"
      Then 操作成功
      When 用戶 "Admin" 查詢外掛 "akismet/akismet"
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found"

  # ==========================================================
  # 多個外掛場景
  # ==========================================================

  Rule: 後置（隔離）- 刪除一個外掛不影響其他外掛

    Example: 刪除一個外掛後其他外掛不受影響
      Given 系統中有以下外掛：
        | plugin              | name        | status   |
        | akismet/akismet     | Akismet     | inactive |
        | hello-dolly/hello   | Hello Dolly | inactive |
        | jetpack/jetpack     | Jetpack     | active   |
      When 用戶 "Admin" 刪除外掛 "akismet/akismet"
      Then 操作成功
      When 用戶 "Admin" 查詢外掛列表
      Then 操作成功
      And 查詢結果應包含 2 個外掛

  # ==========================================================
  # 停用後刪除流程
  # ==========================================================

  Rule: 後置（流程）- 先停用再刪除的完整流程

    Example: 先停用 active 外掛再刪除
      Given 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"，status 為 "inactive"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "inactive"
      When 用戶 "Admin" 刪除外掛 "akismet/akismet"
      Then 操作成功
      And 系統中應不存在外掛 "akismet/akismet"
