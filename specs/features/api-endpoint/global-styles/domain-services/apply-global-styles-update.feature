Feature: ApplyGlobalStylesUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 全域樣式必須存在

    Example: 全域樣式不存在時操作失敗
      When 系統對 GlobalStyles "GS-NONEXISTENT" 執行更新，styles color background "#000000"
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  Rule: 前置（參數）- styles 或 settings 至少需提供其一

    Example: 未提供 styles 與 settings 時操作失敗
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"，styles color background "#ffffff"
      When 系統對 GlobalStyles "GS-001" 執行更新，未提供任何欄位
      Then 操作失敗
      And 錯誤訊息應為 "no fields to update"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 提供 styles 時新 styles 與現有 styles 合併

    Example: 更新 styles 的 color background
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"，styles color background "#ffffff"
      When 系統對 GlobalStyles "GS-001" 執行更新，styles color background "#000000"
      Then 操作成功
      And GlobalStyles "GS-001" 的 styles.color.background 應為 "#000000"

  Rule: 後置（狀態）- 提供 settings 時新 settings 與現有 settings 合併

    Example: 更新 settings 的 color palette
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"，settings color palette "default"
      When 系統對 GlobalStyles "GS-001" 執行更新，settings color palette "custom"
      Then 操作成功
      And GlobalStyles "GS-001" 的 settings.color.palette 應為 "custom"

  Rule: 後置（狀態）- 可同時提供 styles 與 settings 且兩者皆合併

    Example: 同時更新 styles 與 settings
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"，styles color background "#ffffff"，settings color palette "default"
      When 系統對 GlobalStyles "GS-001" 執行更新，styles color background "#000000"，settings color palette "custom"
      Then 操作成功
      And GlobalStyles "GS-001" 的 styles.color.background 應為 "#000000"
      And GlobalStyles "GS-001" 的 settings.color.palette 應為 "custom"

  Rule: 後置（狀態）- 系統自動建立一筆修訂版本

    Example: 更新後系統建立修訂版本
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"，styles color background "#ffffff"
      And 全域樣式 "GS-001" 目前有 0 筆修訂版本
      When 系統對 GlobalStyles "GS-001" 執行更新，styles color background "#000000"
      Then 操作成功
      And 全域樣式 "GS-001" 的修訂版本數量應為 1

  Rule: 後置（狀態）- 回傳更新後的完整全域樣式物件

    Example: 更新後回傳包含 id、title、styles、settings 的完整物件
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"，styles color background "#ffffff"，settings color palette "default"
      When 系統對 GlobalStyles "GS-001" 執行更新，styles color background "#000000"
      Then 操作成功
      And GlobalStyles "GS-001" 的 id 應為 "GS-001"
      And GlobalStyles "GS-001" 應包含 title 欄位
      And GlobalStyles "GS-001" 應包含 styles 欄位
      And GlobalStyles "GS-001" 應包含 settings 欄位
