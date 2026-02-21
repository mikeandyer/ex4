Feature: 更新外掛
  作為系統管理員
  我想要啟用或停用外掛
  以便控制網站上的外掛運行狀態

  # 參考: https://developer.wordpress.org/rest-api/reference/plugins/#update-a-plugin

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新外掛
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 未認證用戶更新外掛 "akismet/akismet"，status 為 "active"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可更新外掛

    Example: Editor 無法更新外掛
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Charlie" 更新外掛 "akismet/akismet"，status 為 "active"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新外掛
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Alice" 更新外掛 "akismet/akismet"，status 為 "active"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新外掛
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Frank" 更新外掛 "akismet/akismet"，status 為 "active"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 存在性
  # ==========================================================

  Rule: 前置（存在性）- 外掛必須存在

    Example: 更新不存在的外掛回傳 404
      When 用戶 "Admin" 更新外掛 "nonexistent/plugin"，status 為 "active"
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found"

  # ==========================================================
  # 啟用外掛
  # ==========================================================

  Rule: 後置（啟用）- 可將 inactive 外掛啟用

    Example: 啟用 inactive 外掛
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"，status 為 "active"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "active"

    Example: 已啟用的外掛再次設為 active 仍成功
      Given 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"，status 為 "active"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "active"

  # ==========================================================
  # 停用外掛
  # ==========================================================

  Rule: 後置（停用）- 可將 active 外掛停用

    Example: 停用 active 外掛
      Given 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"，status 為 "inactive"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "inactive"

    Example: 已停用的外掛再次設為 inactive 仍成功
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"，status 為 "inactive"
      Then 操作成功
      And 外掛 "akismet/akismet" 的 status 應為 "inactive"

  # ==========================================================
  # 回傳欄位
  # ==========================================================

  Rule: 後置（回傳）- 更新成功後回傳完整外掛資訊

    Example: 啟用後回傳更新後的外掛資訊
      Given 系統中有以下外掛：
        | plugin          | name    | status   | version |
        | akismet/akismet | Akismet | inactive | 5.3     |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"，status 為 "active"
      Then 操作成功
      And 查詢結果應包含欄位 "plugin" 為 "akismet/akismet"
      And 查詢結果應包含欄位 "name" 為 "Akismet"
      And 查詢結果應包含欄位 "status" 為 "active"
      And 查詢結果應包含欄位 "version" 為 "5.3"

  # ==========================================================
  # 無效狀態值
  # ==========================================================

  Rule: 前置（參數）- status 只接受 active 或 inactive

    Example: 傳入無效的 status 值
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"，status 為 "enabled"
      Then 操作失敗
      And 錯誤訊息應為 "invalid plugin status"

    Example: 傳入空的 status 值
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"，status 為 ""
      Then 操作失敗
      And 錯誤訊息應為 "invalid plugin status"

  # ==========================================================
  # 唯讀欄位不可變更
  # ==========================================================

  Rule: 前置（唯讀）- 唯讀欄位不可透過更新變更

    Example: 嘗試變更 name 欄位無效（唯讀欄位被忽略）
      Given 系統中有以下外掛：
        | plugin          | name    | status |
        | akismet/akismet | Akismet | active |
      When 用戶 "Admin" 更新外掛 "akismet/akismet"：
        | status   |
        | inactive |
      Then 操作成功
      And 外掛 "akismet/akismet" 的 name 應為 "Akismet"
