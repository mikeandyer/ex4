
Feature: 取得備用導覽選單
  作為具有編輯主題選項能力的用戶
  我想要取得最適合的備用導覽選單
  以便在區塊編輯器中確保導覽選單始終可用

  # 參考: https://github.com/WordPress/wordpress-develop/blob/trunk/src/wp-includes/rest-api/endpoints/class-wp-rest-navigation-fallback-controller.php

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法取得備用導覽選單
      When 未認證用戶取得備用導覽選單
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 用戶需具備 create_posts、edit_theme_options、edit_posts 能力

    Example: Subscriber 無法取得備用導覽選單
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Frank" 取得備用導覽選單
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法取得備用導覽選單
      Given 用戶 "Bob" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Bob" 取得備用導覽選單
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法取得備用導覽選單
      Given 用戶 "Charlie" 認證成功，角色為 "AUTHOR"
      When 用戶 "Charlie" 取得備用導覽選單
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法取得備用導覽選單（缺少 edit_theme_options）
      Given 用戶 "Dave" 認證成功，角色為 "EDITOR"
      When 用戶 "Dave" 取得備用導覽選單
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（權限）- Administrator 可取得備用導覽選單

    Example: Administrator 可取得備用導覽選單
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 取得備用導覽選單
      Then 操作成功

  # ==========================================================
  # 自動建立導覽選單
  # ==========================================================

  Rule: 後置（自動建立）- 無導覽選單時自動建立並回傳

    Example: 系統無導覽選單時自動建立一個
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中沒有任何導覽選單
      When 用戶 "Admin" 取得備用導覽選單
      Then 操作成功
      And 查詢結果應包含欄位 "id" 不為空

  # ==========================================================
  # 回傳既有導覽選單
  # ==========================================================

  Rule: 後置（既有選單）- 有導覽選單時回傳最適合的一個

    Example: 系統有一個導覽選單時回傳該選單
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id     | title       | status  |
        | NAV-01 | Main Menu   | PUBLISH |
      When 用戶 "Admin" 取得備用導覽選單
      Then 操作成功
      And 查詢結果應包含欄位 "id" 為 "NAV-01"

    Example: 系統有多個導覽選單時回傳最適合的一個
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id     | title        | status  | date                |
        | NAV-01 | Old Menu     | PUBLISH | 2026-01-01T10:00:00 |
        | NAV-02 | Recent Menu  | PUBLISH | 2026-02-01T10:00:00 |
      When 用戶 "Admin" 取得備用導覽選單
      Then 操作成功
      And 查詢結果應包含欄位 "id" 不為空

  # ==========================================================
  # 回應結構
  # ==========================================================

  Rule: 後置（回應）- 回傳導覽選單的基本資訊

    Example: 回應包含導覽選單 ID
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id     | title     | status  |
        | NAV-01 | Site Nav  | PUBLISH |
      When 用戶 "Admin" 取得備用導覽選單
      Then 操作成功
      And 查詢結果應包含欄位 "id"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- 支援 view、edit、embed context

    Example: view context 回傳基本欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id     | title     | status  |
        | NAV-01 | Site Nav  | PUBLISH |
      When 用戶 "Admin" 取得備用導覽選單，context 為 "view"
      Then 操作成功
      And 查詢結果應包含欄位 "id"

    Example: edit context 回傳所有欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id     | title     | status  |
        | NAV-01 | Site Nav  | PUBLISH |
      When 用戶 "Admin" 取得備用導覽選單，context 為 "edit"
      Then 操作成功
      And 查詢結果應包含欄位 "id"

    Example: embed context 回傳精簡欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id     | title     | status  |
        | NAV-01 | Site Nav  | PUBLISH |
      When 用戶 "Admin" 取得備用導覽選單，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"

  # ==========================================================
  # 僅忽略非已發布的導覽選單
  # ==========================================================

  Rule: 後置（狀態）- 僅考慮已發布的導覽選單

    Example: 僅有 draft 導覽選單時自動建立新的
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下導覽選單：
        | id     | title      | status |
        | NAV-01 | Draft Menu | DRAFT  |
      When 用戶 "Admin" 取得備用導覽選單
      Then 操作成功
      And 查詢結果應包含欄位 "id" 不為空
