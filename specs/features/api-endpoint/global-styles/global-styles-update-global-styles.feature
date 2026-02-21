Feature: 更新全域樣式
  作為 Administrator
  我想要更新全域樣式設定
  以便自訂網站的佈景主題樣式與設定

  # 參考: https://developer.wordpress.org/rest-api/reference/global-styles/

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證且具備 edit_theme_options 能力

    Example: 未認證用戶無法更新全域樣式
      Given 系統中有全域樣式，ID 為 "GS-001"
      When 未認證用戶更新全域樣式 "GS-001"：
        | styles                              |
        | {"color": {"background": "#f0f0f0"}}|
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Subscriber 無法更新全域樣式
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Eve" 更新全域樣式 "GS-001"：
        | styles                              |
        | {"color": {"background": "#f0f0f0"}}|
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新全域樣式
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Dave" 更新全域樣式 "GS-001"：
        | styles                              |
        | {"color": {"background": "#f0f0f0"}}|
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法更新全域樣式
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Alice" 更新全域樣式 "GS-001"：
        | styles                              |
        | {"color": {"background": "#f0f0f0"}}|
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 無法更新全域樣式
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有全域樣式，ID 為 "GS-001"
      When 用戶 "Charlie" 更新全域樣式 "GS-001"：
        | styles                              |
        | {"color": {"background": "#f0f0f0"}}|
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 更新 styles
  # ==========================================================

  Rule: 後置（更新）- Administrator 可更新 styles 物件

    Example: 更新全域樣式的 styles
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      When 用戶 "Admin" 更新全域樣式 "GS-001" 的 styles 為：
        | color_background | color_text | typography_fontSize |
        | #f0f0f0          | #333333    | 18px                |
      Then 操作成功
      And 查詢結果的 styles 不為空
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "styles"

  # ==========================================================
  # 更新 settings
  # ==========================================================

  Rule: 後置（更新）- Administrator 可更新 settings 物件

    Example: 更新全域樣式的 settings
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      When 用戶 "Admin" 更新全域樣式 "GS-001" 的 settings 為：
        | color_custom | color_link | typography_customFontSize |
        | true         | true       | false                     |
      Then 操作成功
      And 查詢結果的 settings 不為空
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "settings"

  # ==========================================================
  # 同時更新 styles 與 settings
  # ==========================================================

  Rule: 後置（更新）- 可同時更新 styles 與 settings

    Example: 同時更新 styles 和 settings
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      When 用戶 "Admin" 更新全域樣式 "GS-001" 的 styles 與 settings：
        | styles_color_background | settings_color_custom |
        | #ffffff                 | false                 |
      Then 操作成功
      And 查詢結果的 styles 不為空
      And 查詢結果的 settings 不為空

  # ==========================================================
  # 不存在的資源
  # ==========================================================

  Rule: 前置（存在性）- 全域樣式必須存在

    Example: 更新不存在的全域樣式回傳 404
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 更新全域樣式 "NONEXIST" 的 styles 為：
        | color_background |
        | #f0f0f0          |
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  # ==========================================================
  # 回應結構
  # ==========================================================

  Rule: 後置（回應）- 更新後回傳完整全域樣式物件

    Example: 更新後回傳包含所有欄位
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下全域樣式：
        | id     | title         |
        | GS-001 | Custom Styles |
      When 用戶 "Admin" 更新全域樣式 "GS-001" 的 styles 為：
        | color_background |
        | #f0f0f0          |
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "styles"
      And 查詢結果應包含欄位 "settings"
      And 查詢結果應包含欄位 "title"
