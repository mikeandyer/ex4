Feature: UpdateMenuLocations

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 佈景主題已註冊以下選單位置：
      | name      | description |
      | primary   | 主要導覽    |
      | secondary | 次要導覽    |
      | footer    | 頁尾導覽    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 導覽選單必須存在

    Example: 導覽選單不存在時操作失敗
      When 系統更新導覽選單 "MENU-NONEXISTENT" 的位置指派，locations ["primary"]
      Then 操作失敗
      And 錯誤訊息應為 "nav menu not found"

  Rule: 前置（參數）- locations 為選填且每個值需為已註冊的選單位置 slug

    Example: 無效的位置 slug 時操作失敗
      Given 系統中有導覽選單 "MENU-001"，name "主選單"
      When 系統更新導覽選單 "MENU-001" 的位置指派，locations ["nonexistent"]
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 指定 locations 時應先解除所有舊指派再設定新的位置指派

    Example: 取代語義更新位置指派
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，locations ["primary"]
      When 系統更新導覽選單 "MENU-001" 的位置指派，locations ["secondary", "footer"]
      Then 操作成功
      And 導覽選單 "MENU-001" 的 locations 應包含 "secondary"
      And 導覽選單 "MENU-001" 的 locations 應包含 "footer"
      And 導覽選單 "MENU-001" 的 locations 不應包含 "primary"

  Rule: 後置（狀態）- 未指定 locations 時不進行位置指派操作

    Example: 未指定 locations 時保持不變
      Given 系統中有導覽選單 "MENU-001"，name "主選單"，locations ["primary"]
      When 系統更新導覽選單 "MENU-001" 的位置指派，locations 未提供
      Then 操作成功
      And 導覽選單 "MENU-001" 的 locations 應包含 "primary"
