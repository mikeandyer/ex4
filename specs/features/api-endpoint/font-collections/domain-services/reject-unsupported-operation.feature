Feature: RejectUnsupportedOperation

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 建立操作一律不被支援

    Example: Administrator 嘗試建立字型集合被拒絕
      When 系統對字型集合執行不支援的操作，requesterId "Alice"，requesterRole "ADMINISTRATOR"，operation "create"
      Then 操作失敗
      And 錯誤訊息應為 "method not allowed"

  Rule: 前置（狀態）- 更新操作一律不被支援

    Example: Administrator 嘗試更新字型集合被拒絕
      When 系統對字型集合執行不支援的操作，requesterId "Alice"，requesterRole "ADMINISTRATOR"，operation "update"
      Then 操作失敗
      And 錯誤訊息應為 "method not allowed"

  Rule: 前置（狀態）- 刪除操作一律不被支援

    Example: Administrator 嘗試刪除字型集合被拒絕
      When 系統對字型集合執行不支援的操作，requesterId "Alice"，requesterRole "ADMINISTRATOR"，operation "delete"
      Then 操作失敗
      And 錯誤訊息應為 "method not allowed"

  Rule: 前置（參數）- operation 為必要參數

    Example: 未指定 operation 時操作失敗
      When 系統對字型集合執行不支援的操作，requesterId "Alice"，requesterRole "ADMINISTRATOR"，operation ""
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 無論請求者身份或角色操作一律失敗

    Example: Editor 嘗試建立字型集合同樣被拒絕
      When 系統對字型集合執行不支援的操作，requesterId "Bob"，requesterRole "EDITOR"，operation "create"
      Then 操作失敗
      And 錯誤訊息應為 "method not allowed"

  Rule: 後置（狀態）- 無任何狀態變更

    Example: 拒絕操作後系統狀態不變
      Given 系統中已註冊字型集合 "google-fonts"，name "Google Fonts"
      When 系統對字型集合執行不支援的操作，requesterId "Alice"，requesterRole "ADMINISTRATOR"，operation "delete"
      Then 操作失敗
      And 錯誤訊息應為 "method not allowed"
      And 字型集合 "google-fonts" 應仍存在
