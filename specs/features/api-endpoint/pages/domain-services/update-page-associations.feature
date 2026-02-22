Feature: UpdatePageAssociations

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統更新頁面 "PAGE-NONEXISTENT" 的關聯資料，featured_media 100
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（參數）- featured_media 與 meta 皆為選填

    Example: 僅更新 featured_media
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      And 系統中有附件 "ATTACH-001"
      When 系統更新頁面 "PAGE-001" 的關聯資料，featured_media "ATTACH-001"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 若提供 featured_media 應更新為指定的 attachment ID

    Example: 更新特色圖片
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      And 系統中有附件 "ATTACH-002"
      When 系統更新頁面 "PAGE-001" 的關聯資料，featured_media "ATTACH-002"
      Then 操作成功
      And 頁面 "PAGE-001" 的 featured_media 應為 "ATTACH-002"

  Rule: 後置（狀態）- 若提供 featured_media 為 0 應移除特色圖片

    Example: 移除特色圖片
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，featured_media "ATTACH-001"
      When 系統更新頁面 "PAGE-001" 的關聯資料，featured_media 0
      Then 操作成功
      And 頁面 "PAGE-001" 的 featured_media 應為 0

  Rule: 後置（狀態）- 若提供 meta 應更新自訂中繼資料

    Example: 更新自訂中繼資料
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統更新頁面 "PAGE-001" 的關聯資料，meta:
        | key        | value      |
        | custom_key | new_value  |
      Then 操作成功
      And 頁面 "PAGE-001" 的 meta "custom_key" 應為 "new_value"
