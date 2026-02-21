Feature: 安裝外掛
  作為系統管理員
  我想要從 WordPress.org 安裝外掛
  以便擴展網站功能

  # 參考: https://developer.wordpress.org/rest-api/reference/plugins/#create-install-a-plugin

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法安裝外掛
      When 未認證用戶安裝外掛，slug 為 "akismet"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可安裝外掛

    Example: Editor 無法安裝外掛
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 安裝外掛，slug 為 "akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法安裝外掛
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 安裝外掛，slug 為 "akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法安裝外掛
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 安裝外掛，slug 為 "akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法安裝外掛
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 安裝外掛，slug 為 "akismet"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- slug 為必填

    Example: 未提供 slug 無法安裝外掛
      When 用戶 "Admin" 安裝外掛但未提供 slug
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

    Example: 無效的 slug（WordPress.org 不存在）
      When 用戶 "Admin" 安裝外掛，slug 為 "this-plugin-does-not-exist-xyz"
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found on wordpress.org"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設安裝後狀態為 inactive

    Example: 安裝外掛後預設為 inactive
      When 用戶 "Admin" 安裝外掛，slug 為 "akismet"
      Then 操作成功
      And 外掛的 status 應為 "inactive"
      And 外掛的 plugin 應為 "akismet/akismet"
      And 外掛的 name 不為空
      And 外掛的 version 不為空

  # ==========================================================
  # 安裝並啟用
  # ==========================================================

  Rule: 後置（狀態）- 可安裝並同時啟用外掛

    Example: 安裝外掛並指定為 active
      When 用戶 "Admin" 安裝外掛，slug 為 "akismet"，status 為 "active"
      Then 操作成功
      And 外掛的 status 應為 "active"

    Example: 安裝外掛並明確指定為 inactive
      When 用戶 "Admin" 安裝外掛，slug 為 "hello-dolly"，status 為 "inactive"
      Then 操作成功
      And 外掛的 status 應為 "inactive"

  # ==========================================================
  # 重複安裝
  # ==========================================================

  Rule: 前置（唯一性）- 不可重複安裝已存在的外掛

    Example: 安裝已存在的外掛應失敗
      Given 系統中有以下外掛：
        | plugin          | name    | status   |
        | akismet/akismet | Akismet | inactive |
      When 用戶 "Admin" 安裝外掛，slug 為 "akismet"
      Then 操作失敗
      And 錯誤訊息應為 "plugin already installed"

  # ==========================================================
  # 回傳欄位
  # ==========================================================

  Rule: 後置（回傳）- 安裝成功後回傳完整外掛資訊

    Example: 安裝成功回傳外掛詳細資訊
      When 用戶 "Admin" 安裝外掛，slug 為 "akismet"
      Then 操作成功
      And 查詢結果應包含欄位 "plugin" 不為空
      And 查詢結果應包含欄位 "name" 不為空
      And 查詢結果應包含欄位 "version" 不為空
      And 查詢結果應包含欄位 "status" 為 "inactive"
      And 查詢結果應包含欄位 "author" 不為空

  # ==========================================================
  # 無效狀態值
  # ==========================================================

  Rule: 前置（參數）- status 只接受 active 或 inactive

    Example: 傳入無效的 status 值
      When 用戶 "Admin" 安裝外掛，slug 為 "akismet"，status 為 "enabled"
      Then 操作失敗
      And 錯誤訊息應為 "invalid plugin status"
