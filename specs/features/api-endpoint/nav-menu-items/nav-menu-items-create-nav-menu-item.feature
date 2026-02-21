
Feature: 建立選單項目
  作為 Administrator
  我想要建立新的選單項目
  以便在導覽選單中加入連結

  # 參考: https://developer.wordpress.org/rest-api/reference/nav-menu-items/#create-a-nav-menu-item

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
    And 系統中有以下導覽選單：
      | id      | name     | slug      |
      | MENU-01 | 主選單   | main-menu |

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法建立選單項目
      When 未認證用戶建立選單項目，type 為 "custom"，title 為 "首頁"，url 為 "https://example.com"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 edit_theme_options 能力（Administrator）

    Example: Editor 無法建立選單項目
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 建立選單項目，type 為 "custom"，title 為 "首頁"，url 為 "https://example.com"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法建立選單項目
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 建立選單項目，type 為 "custom"，title 為 "首頁"，url 為 "https://example.com"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法建立選單項目
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 建立選單項目，type 為 "custom"，title 為 "首頁"，url 為 "https://example.com"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法建立選單項目
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 建立選單項目，type 為 "custom"，title 為 "首頁"，url 為 "https://example.com"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 參數驗證
  # ==========================================================

  Rule: 前置（參數）- type 和 menus 為必填

    Example: 未提供 type 無法建立選單項目
      When 用戶 "Admin" 建立選單項目，title 為 "首頁"，url 為 "https://example.com"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "type is required"

    Example: 未提供 menus 無法建立選單項目
      When 用戶 "Admin" 建立選單項目，type 為 "custom"，title 為 "首頁"，url 為 "https://example.com"
      Then 操作失敗
      And 錯誤訊息應為 "menus is required"

  Rule: 前置（參數）- custom 類型需要 url 和 title

    Example: custom 類型未提供 url 無法建立
      When 用戶 "Admin" 建立選單項目，type 為 "custom"，title 為 "首頁"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "url is required for custom type"

    Example: custom 類型未提供 title 無法建立
      When 用戶 "Admin" 建立選單項目，type 為 "custom"，url 為 "https://example.com"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "title is required for custom type"

  Rule: 前置（參數）- post_type 類型需要 object 和 object_id

    Example: post_type 類型未提供 object 無法建立
      When 用戶 "Admin" 建立選單項目，type 為 "post_type"，object_id 為 "POST-001"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "object is required for post_type type"

    Example: post_type 類型未提供 object_id 無法建立
      When 用戶 "Admin" 建立選單項目，type 為 "post_type"，object 為 "post"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "object_id is required for post_type type"

  Rule: 前置（參數）- taxonomy 類型需要 object 和 object_id

    Example: taxonomy 類型未提供 object 無法建立
      When 用戶 "Admin" 建立選單項目，type 為 "taxonomy"，object_id 為 "CAT-01"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "object is required for taxonomy type"

    Example: taxonomy 類型未提供 object_id 無法建立
      When 用戶 "Admin" 建立選單項目，type 為 "taxonomy"，object 為 "category"，menus 為 "MENU-01"
      Then 操作失敗
      And 錯誤訊息應為 "object_id is required for taxonomy type"

  # ==========================================================
  # 建立 custom 類型選單項目
  # ==========================================================

  Rule: 後置（custom）- 可建立自訂連結類型的選單項目

    Example: 建立自訂連結選單項目
      When 用戶 "Admin" 建立選單項目：
        | type   | title  | url                 | menus   |
        | custom | 首頁   | https://example.com | MENU-01 |
      Then 操作成功
      And 選單項目的 title rendered 應為 "首頁"
      And 選單項目的 url 應為 "https://example.com"
      And 選單項目的 type 應為 "custom"
      And 選單項目的 menus 應為 "MENU-01"
      And 選單項目的 status 應為 "publish"

  # ==========================================================
  # 建立 post_type 類型選單項目
  # ==========================================================

  Rule: 後置（post_type）- 可建立文章類型的選單項目

    Example: 建立連結到文章的選單項目
      Given 系統中有以下文章：
        | id       | author | title      | status  |
        | POST-001 | Admin  | 歡迎文章   | PUBLISH |
      When 用戶 "Admin" 建立選單項目：
        | type      | object | object_id | menus   |
        | post_type | post   | POST-001  | MENU-01 |
      Then 操作成功
      And 選單項目的 type 應為 "post_type"
      And 選單項目的 object 應為 "post"
      And 選單項目的 object_id 應為 "POST-001"

  # ==========================================================
  # 建立 taxonomy 類型選單項目
  # ==========================================================

  Rule: 後置（taxonomy）- 可建立分類法類型的選單項目

    Example: 建立連結到分類的選單項目
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Admin" 建立選單項目：
        | type     | object   | object_id | menus   |
        | taxonomy | category | CAT-01    | MENU-01 |
      Then 操作成功
      And 選單項目的 type 應為 "taxonomy"
      And 選單項目的 object 應為 "category"
      And 選單項目的 object_id 應為 "CAT-01"

  # ==========================================================
  # 選用欄位
  # ==========================================================

  Rule: 後置（選用欄位）- 可設定其他選用欄位

    Example: 建立選單項目並設定 parent（子選單項目）
      Given 導覽選單 "MENU-01" 包含以下選單項目：
        | id      | title    | url                 | type   | status  | menu_order |
        | ITEM-01 | 父項目   | https://example.com | custom | publish | 1          |
      When 用戶 "Admin" 建立選單項目：
        | type   | title    | url                       | menus   | parent  | menu_order |
        | custom | 子項目   | https://example.com/child | MENU-01 | ITEM-01 | 1          |
      Then 操作成功
      And 選單項目的 parent 應為 "ITEM-01"

    Example: 建立選單項目並設定 target 為 _blank
      When 用戶 "Admin" 建立選單項目：
        | type   | title    | url                   | menus   | target |
        | custom | 外部連結 | https://external.com  | MENU-01 | _blank |
      Then 操作成功
      And 選單項目的 target 應為 "_blank"

    Example: 建立選單項目並設定 CSS classes
      When 用戶 "Admin" 建立選單項目：
        | type   | title  | url                 | menus   | classes          |
        | custom | 首頁   | https://example.com | MENU-01 | ["highlight", "bold"] |
      Then 操作成功
      And 選單項目的 classes 應包含 "highlight"

    Example: 建立選單項目並設定 attr_title 和 description
      When 用戶 "Admin" 建立選單項目：
        | type   | title  | url                 | menus   | attr_title | description  |
        | custom | 首頁   | https://example.com | MENU-01 | 首頁提示   | 回到首頁     |
      Then 操作成功
      And 選單項目的 attr_title 應為 "首頁提示"
      And 選單項目的 description 應為 "回到首頁"

    Example: 建立選單項目並設定 menu_order
      When 用戶 "Admin" 建立選單項目：
        | type   | title  | url                 | menus   | menu_order |
        | custom | 首頁   | https://example.com | MENU-01 | 5          |
      Then 操作成功
      And 選單項目的 menu_order 應為 5
