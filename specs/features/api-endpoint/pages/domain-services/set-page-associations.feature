Feature: SetPageAssociations

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統設定頁面 "PAGE-NONEXISTENT" 的關聯資料，featured_media 100
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（參數）- featured_media 為選填且必須為有效的 attachment ID

    Example: 無效的 attachment ID 操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統設定頁面 "PAGE-001" 的關聯資料，featured_media 99999
      Then 操作失敗
      And 錯誤訊息應為 "invalid attachment id"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 指定 featured_media 時頁面應設定特色圖片

    Example: 設定特色圖片
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      And 系統中有附件 "ATTACH-001"
      When 系統設定頁面 "PAGE-001" 的關聯資料，featured_media "ATTACH-001"
      Then 操作成功
      And 頁面 "PAGE-001" 的 featured_media 應為 "ATTACH-001"

  Rule: 後置（狀態）- 未指定 featured_media 時 featured_media 應為 0

    Example: 未設定特色圖片時預設為 0
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統設定頁面 "PAGE-001" 的關聯資料
      Then 操作成功
      And 頁面 "PAGE-001" 的 featured_media 應為 0

  Rule: 後置（狀態）- 指定 meta 時頁面應設定對應的自訂中繼資料

    Example: 設定自訂中繼資料
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統設定頁面 "PAGE-001" 的關聯資料，meta:
        | key         | value       |
        | custom_key  | custom_val  |
      Then 操作成功
      And 頁面 "PAGE-001" 的 meta "custom_key" 應為 "custom_val"
