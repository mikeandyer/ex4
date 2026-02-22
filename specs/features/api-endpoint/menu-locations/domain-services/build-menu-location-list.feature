Feature: BuildMenuLocationList

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無額外參數限制（唯讀操作）

    Example: 無參數時正常執行
      Given 佈景主題已註冊以下選單位置：
        | name    | description |
        | primary | 主要導覽    |
      When 系統查詢所有已註冊的選單位置
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 若佈景主題未註冊任何選單位置應回傳空陣列

    Example: 無選單位置時回傳空陣列
      Given 佈景主題未註冊任何選單位置
      When 系統查詢所有已註冊的選單位置
      Then 操作成功
      And 查詢結果應為空陣列

  Rule: 後置（狀態）- 每筆記錄應包含 name、description、menu 欄位

    Example: 回傳完整欄位
      Given 佈景主題已註冊以下選單位置：
        | name    | description |
        | primary | 主要導覽    |
      And 選單位置 "primary" 已指派導覽選單 "MENU-001"
      When 系統查詢所有已註冊的選單位置
      Then 操作成功
      And 查詢結果第一筆應包含欄位 "name"
      And 查詢結果第一筆應包含欄位 "description"
      And 查詢結果第一筆應包含欄位 "menu"

  Rule: 後置（狀態）- 未指派選單的位置其 menu 欄位應回傳 0

    Example: 未指派選單時 menu 為 0
      Given 佈景主題已註冊以下選單位置：
        | name    | description |
        | primary | 主要導覽    |
      And 選單位置 "primary" 尚未指派任何導覽選單
      When 系統查詢所有已註冊的選單位置
      Then 操作成功
      And 查詢結果中選單位置 "primary" 的 menu 應為 0

  Rule: 後置（狀態）- 不支援分頁應一律回傳所有已註冊的選單位置

    Example: 回傳所有選單位置
      Given 佈景主題已註冊以下選單位置：
        | name      | description |
        | primary   | 主要導覽    |
        | secondary | 次要導覽    |
        | footer    | 頁尾導覽    |
      When 系統查詢所有已註冊的選單位置
      Then 操作成功
      And 查詢結果應包含 3 筆選單位置
