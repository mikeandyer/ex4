Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有以下導覽選單：
      | id       | name     |
      | MENU-001 | 主選單   |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- type 為必填且必須為有效值

    Example: 未提供 type 時操作失敗
      When 系統驗證建立選單項目輸入，type 未提供，menus "MENU-001"
      Then 操作失敗
      And 錯誤訊息應為 "type is required"

    Example: 無效的 type 值時操作失敗
      When 系統驗證建立選單項目輸入，type "invalid"，menus "MENU-001"
      Then 操作失敗
      And 錯誤訊息應為 "type is required"

  Rule: 前置（參數）- menus 為必填且需為有效的導覽選單 ID

    Example: 未提供 menus 時操作失敗
      When 系統驗證建立選單項目輸入，type "custom"，menus 未提供，title "首頁"，url "https://example.com"
      Then 操作失敗
      And 錯誤訊息應為 "menus is required"

  Rule: 前置（參數）- type 為 custom 時 title 為必填

    Example: custom 類型未提供 title 時操作失敗
      When 系統驗證建立選單項目輸入，type "custom"，menus "MENU-001"，url "https://example.com"
      Then 操作失敗
      And 錯誤訊息應為 "title is required for custom type"

  Rule: 前置（參數）- type 為 custom 時 url 為必填

    Example: custom 類型未提供 url 時操作失敗
      When 系統驗證建立選單項目輸入，type "custom"，menus "MENU-001"，title "首頁"
      Then 操作失敗
      And 錯誤訊息應為 "url is required for custom type"

  Rule: 前置（參數）- type 為 post_type 時 object 為必填

    Example: post_type 類型未提供 object 時操作失敗
      When 系統驗證建立選單項目輸入，type "post_type"，menus "MENU-001"，object_id "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "object is required for post_type type"

  Rule: 前置（參數）- type 為 post_type 時 object_id 為必填

    Example: post_type 類型未提供 object_id 時操作失敗
      When 系統驗證建立選單項目輸入，type "post_type"，menus "MENU-001"，object "post"
      Then 操作失敗
      And 錯誤訊息應為 "object_id is required for post_type type"

  Rule: 前置（參數）- type 為 taxonomy 時 object 為必填

    Example: taxonomy 類型未提供 object 時操作失敗
      When 系統驗證建立選單項目輸入，type "taxonomy"，menus "MENU-001"，object_id "CAT-001"
      Then 操作失敗
      And 錯誤訊息應為 "object is required for taxonomy type"

  Rule: 前置（參數）- type 為 taxonomy 時 object_id 為必填

    Example: taxonomy 類型未提供 object_id 時操作失敗
      When 系統驗證建立選單項目輸入，type "taxonomy"，menus "MENU-001"，object "category"
      Then 操作失敗
      And 錯誤訊息應為 "object_id is required for taxonomy type"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 有效輸入驗證通過時操作成功

    Example: custom 類型有效輸入驗證成功
      When 系統驗證建立選單項目輸入，type "custom"，menus "MENU-001"，title "首頁"，url "https://example.com"
      Then 操作成功

    Example: post_type 類型有效輸入驗證成功
      When 系統驗證建立選單項目輸入，type "post_type"，menus "MENU-001"，object "post"，object_id "POST-001"
      Then 操作成功

    Example: taxonomy 類型有效輸入驗證成功
      When 系統驗證建立選單項目輸入，type "taxonomy"，menus "MENU-001"，object "category"，object_id "CAT-001"
      Then 操作成功

    Example: post_type_archive 類型有效輸入驗證成功
      When 系統驗證建立選單項目輸入，type "post_type_archive"，menus "MENU-001"
      Then 操作成功
