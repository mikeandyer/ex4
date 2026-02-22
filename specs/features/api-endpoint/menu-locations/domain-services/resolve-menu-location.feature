Feature: ResolveMenuLocation

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- location_name 必須存在於佈景主題已註冊的選單位置中

    Example: 選單位置不存在時操作失敗
      When 系統查詢選單位置 "nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "menu location not found"

  Rule: 前置（參數）- location_name 為必填

    Example: 未提供 location_name 時操作失敗
      When 系統查詢選單位置，location_name 未提供
      Then 操作失敗
      And 錯誤訊息應為 "menu location not found"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳欄位應包含 name、description、menu

    Example: 回傳完整選單位置資訊
      Given 佈景主題已註冊以下選單位置：
        | name    | description |
        | primary | 主要導覽    |
      And 選單位置 "primary" 已指派導覽選單 "MENU-001"
      When 系統查詢選單位置 "primary"
      Then 操作成功
      And 查詢結果的 name 應為 "primary"
      And 查詢結果的 description 應為 "主要導覽"
      And 查詢結果應包含欄位 "menu"

  Rule: 後置（狀態）- 若該位置尚未指派選單其 menu 欄位應回傳 0

    Example: 未指派選單時 menu 為 0
      Given 佈景主題已註冊以下選單位置：
        | name    | description |
        | primary | 主要導覽    |
      And 選單位置 "primary" 尚未指派任何導覽選單
      When 系統查詢選單位置 "primary"
      Then 操作成功
      And 查詢結果的 menu 應為 0
