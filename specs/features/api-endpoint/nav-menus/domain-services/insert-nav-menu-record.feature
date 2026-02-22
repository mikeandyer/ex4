Feature: InsertNavMenuRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 基本參數時操作成功
      When 系統建立導覽選單記錄，name "主選單"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- id 應由系統自動產生

    Example: 建立導覽選單後 id 自動產生
      When 系統建立導覽選單記錄，name "主選單"
      Then 操作成功
      And 導覽選單的 id 應已設定

  Rule: 後置（狀態）- description 未指定時應預設為空字串

    Example: 未指定 description 時預設為空字串
      When 系統建立導覽選單記錄，name "主選單"
      Then 操作成功
      And 導覽選單的 description 應為 ""

  Rule: 後置（狀態）- auto_add 未指定時應預設為 false

    Example: 未指定 auto_add 時預設為 false
      When 系統建立導覽選單記錄，name "主選單"
      Then 操作成功
      And 導覽選單的 auto_add 應為 false

  Rule: 後置（狀態）- 未提供 slug 時應由 name 自動生成

    Example: 從 name 自動生成 slug
      When 系統建立導覽選單記錄，name "主選單"
      Then 操作成功
      And 導覽選單的 slug 應已設定

  Rule: 後置（狀態）- 提供自訂 slug 時應使用指定值

    Example: 自訂 slug 正確寫入
      When 系統建立導覽選單記錄，name "主選單"，slug "main-menu"
      Then 操作成功
      And 導覽選單的 slug 應為 "main-menu"

  Rule: 後置（狀態）- slug 與現有選單碰撞時應自動加上 -2 後綴去重

    Example: slug 碰撞時自動加 -2 後綴
      Given 系統中有導覽選單 "MENU-EXISTING"，slug "main-menu"
      When 系統建立導覽選單記錄，name "主選單"，slug "main-menu"
      Then 操作成功
      And 導覽選單的 slug 應為 "main-menu-2"

  Rule: 後置（狀態）- 指定 meta 時應設定對應的自訂中繼資料

    Example: 指定 meta 時正確設定
      When 系統建立導覽選單記錄，name "主選單"，meta_key "custom_key"，meta_value "custom_value"
      Then 操作成功
      And 導覽選單的 meta 應包含 "custom_key"
