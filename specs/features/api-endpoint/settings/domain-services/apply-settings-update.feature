Feature: ApplySettingsUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 至少須提供一個要更新的設定欄位

    Example: 提供 title 進行部分更新
      Given 系統中有以下網站設定：
        | key   | value             |
        | title | My WordPress Site |
      When 系統對網站設定執行部分更新，title "New Site Title"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新，未提供的欄位保持原值

    Example: 僅更新 title，其餘欄位保持不變
      Given 系統中有以下網站設定：
        | key         | value             |
        | title       | My WordPress Site |
        | description | Just another site |
      When 系統對網站設定執行部分更新，title "New Site Title"
      Then 操作成功
      And SiteSettings 的 title 應為 "New Site Title"
      And SiteSettings 的 description 應為 "Just another site"

  Rule: 後置（狀態）- 可同時更新多個欄位

    Example: 同時更新 title 與 description
      Given 系統中有以下網站設定：
        | key         | value             |
        | title       | My WordPress Site |
        | description | Just another site |
      When 系統對網站設定執行部分更新，title "New Title"，description "New Tagline"
      Then 操作成功
      And SiteSettings 的 title 應為 "New Title"
      And SiteSettings 的 description 應為 "New Tagline"

  Rule: 後置（狀態）- site_logo 設為 0 時表示清除網站 Logo

    Example: 清除網站 Logo
      Given 系統中有以下網站設定：
        | key       | value |
        | site_logo | 42    |
      When 系統對網站設定執行部分更新，site_logo 0
      Then 操作成功
      And SiteSettings 的 site_logo 應為 0

  Rule: 後置（狀態）- site_icon 設為 0 時表示清除網站圖示

    Example: 清除網站圖示
      Given 系統中有以下網站設定：
        | key       | value |
        | site_icon | 55    |
      When 系統對網站設定執行部分更新，site_icon 0
      Then 操作成功
      And SiteSettings 的 site_icon 應為 0

  Rule: 後置（狀態）- 更新完成後回傳完整的設定物件

    Example: 更新後回傳包含所有欄位的設定物件
      Given 系統中有以下網站設定：
        | key         | value             |
        | title       | My WordPress Site |
        | description | Just another site |
        | timezone    | UTC               |
      When 系統對網站設定執行部分更新，timezone "Asia/Taipei"
      Then 操作成功
      And 查詢結果的 title 應為 "My WordPress Site"
      And 查詢結果的 description 應為 "Just another site"
      And 查詢結果的 timezone 應為 "Asia/Taipei"
