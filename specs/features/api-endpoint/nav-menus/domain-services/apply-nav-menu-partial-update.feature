Feature: ApplyNavMenuPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導覽選單必須存在

    Example: 導覽選單不存在時操作失敗
      When 系統對導覽選單 "MENU-NONEXISTENT" 執行部分更新，name "新名稱"
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 提供部分欄位時操作成功
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，slug "main-menu"，description "網站導覽"
      When 系統對導覽選單 "MENU-001" 執行部分更新，name "新主選單"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新且未提供的欄位保持原值

    Example: 部分更新 name 時僅 name 變更
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，slug "main-menu"，description "網站導覽"
      When 系統對導覽選單 "MENU-001" 執行部分更新，name "新主選單"
      Then 操作成功
      And 導覽選單 "MENU-001" 的 name 應為 "新主選單"
      And 導覽選單 "MENU-001" 的 slug 應為 "main-menu"
      And 導覽選單 "MENU-001" 的 description 應為 "網站導覽"

  Rule: 後置（狀態）- 提供 slug 時 slug 應更新為新值

    Example: 更新 slug
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，slug "main-menu"
      When 系統對導覽選單 "MENU-001" 執行部分更新，slug "new-main-menu"
      Then 操作成功
      And 導覽選單 "MENU-001" 的 slug 應為 "new-main-menu"

  Rule: 後置（狀態）- 提供 description 時描述應更新為新值

    Example: 更新 description
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，description "舊描述"
      When 系統對導覽選單 "MENU-001" 執行部分更新，description "新描述"
      Then 操作成功
      And 導覽選單 "MENU-001" 的 description 應為 "新描述"

  Rule: 後置（狀態）- 提供 auto_add 時自動加入設定應更新為新值

    Example: 更新 auto_add
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，auto_add false
      When 系統對導覽選單 "MENU-001" 執行部分更新，auto_add true
      Then 操作成功
      And 導覽選單 "MENU-001" 的 auto_add 應為 true

  Rule: 後置（狀態）- 提供 meta 時自訂中繼資料應更新為新值

    Example: 更新 meta
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統對導覽選單 "MENU-001" 執行部分更新，meta_key "custom_key"，meta_value "new_value"
      Then 操作成功
      And 導覽選單 "MENU-001" 的 meta 應包含 "custom_key"

  Rule: 後置（狀態）- 可同時更新多個欄位

    Example: 同時更新 name 和 description
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，description "舊描述"
      When 系統對導覽選單 "MENU-001" 執行部分更新，name "新主選單"，description "新描述"
      Then 操作成功
      And 導覽選單 "MENU-001" 的 name 應為 "新主選單"
      And 導覽選單 "MENU-001" 的 description 應為 "新描述"
