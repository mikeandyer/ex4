
Feature: 建立導覽選單
  作為 Administrator
  我想要建立一個新的導覽選單
  以便組織網站上的導覽結構

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menus/#create-a-nav-menu

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立導覽選單
      When 未認證用戶建立導覽選單，名稱為 "主選單"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法建立導覽選單
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立導覽選單，名稱為 "主選單"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立導覽選單
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立導覽選單，名稱為 "主選單"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立導覽選單
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立導覽選單，名稱為 "主選單"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立導覽選單
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 建立導覽選單，名稱為 "主選單"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- 名稱為必填

    Example: 未提供名稱無法建立導覽選單
      When 用戶 "Admin" 建立導覽選單但未提供名稱
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

    Example: 名稱為空字串無法建立導覽選單
      When 用戶 "Admin" 建立導覽選單，名稱為 ""
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 建立導覽選單的預設值

    Example: 建立導覽選單時預設值
      When 用戶 "Admin" 建立導覽選單，名稱為 "主選單"
      Then 操作成功
      And 導覽選單的名稱應為 "主選單"
      And 導覽選單的 description 應為 ""
      And 導覽選單的 auto_add 應為 false

  # ==========================================================
  # Slug 自動生成
  # ==========================================================

  Rule: 後置（slug）- 自動生成 slug

    Example: 建立導覽選單時自動產生 slug
      When 用戶 "Admin" 建立導覽選單，名稱為 "Main Navigation"
      Then 操作成功
      And 導覽選單的 slug 不為空

    Example: slug 重複時自動加數字後綴
      Given 系統中已有導覽選單，slug 為 "main-menu"
      When 用戶 "Admin" 建立導覽選單，名稱為 "Main Menu"
      Then 操作成功
      And 導覽選單的 slug 應為 "main-menu-2"

    Example: 可自訂 slug
      When 用戶 "Admin" 建立導覽選單，名稱為 "主選單"，slug 為 "custom-nav"
      Then 操作成功
      And 導覽選單的 slug 應為 "custom-nav"

  # ==========================================================
  # 描述 (description)
  # ==========================================================

  Rule: 後置（描述）- 可設定導覽選單描述

    Example: 建立導覽選單並設定描述
      When 用戶 "Admin" 建立導覽選單，名稱為 "主選單"，description 為 "網站的主要導覽選單"
      Then 操作成功
      And 導覽選單的 description 應為 "網站的主要導覽選單"

  # ==========================================================
  # auto_add 設定
  # ==========================================================

  Rule: 後置（auto_add）- 可設定自動加入新頁面

    Example: 建立導覽選單並啟用 auto_add
      When 用戶 "Admin" 建立導覽選單，名稱為 "主選單"，auto_add 為 true
      Then 操作成功
      And 導覽選單的 auto_add 應為 true

  # ==========================================================
  # locations 設定
  # ==========================================================

  Rule: 後置（locations）- 可指定選單位置

    Example: 建立導覽選單並指定位置
      When 用戶 "Admin" 建立導覽選單，名稱為 "主選單"，locations 為 ["primary"]
      Then 操作成功
      And 導覽選單的 locations 應包含 "primary"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可設定自訂中繼資料

    Example: 建立導覽選單並設定 meta
      When 用戶 "Admin" 建立導覽選單，名稱為 "主選單"，meta 為 {"style": "dropdown"}
      Then 操作成功
      And 導覽選單的 meta 應包含 "style" 為 "dropdown"

  # ==========================================================
  # 完整欄位
  # ==========================================================

  Rule: 後置（完整欄位）- 可建立包含所有欄位的導覽選單

    Example: 建立包含完整欄位的導覽選單
      When 用戶 "Admin" 建立導覽選單：
        | name     | description    | slug      | auto_add |
        | 主選單   | 網站主要導覽   | main-nav  | true     |
      Then 操作成功
      And 導覽選單的名稱應為 "主選單"
      And 導覽選單的 description 應為 "網站主要導覽"
      And 導覽選單的 slug 應為 "main-nav"
      And 導覽選單的 auto_add 應為 true
