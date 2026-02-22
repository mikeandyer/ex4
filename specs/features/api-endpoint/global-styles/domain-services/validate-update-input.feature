Feature: ValidateUpdateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- globalStylesId 對應的全域樣式必須存在

    Example: 全域樣式不存在時操作失敗
      When 系統驗證更新全域樣式輸入，globalStylesId "GS-NONEXISTENT"，styles color background "#000000"
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  Rule: 前置（參數）- styles 為選填 nullable 物件

    Example: styles 為 null 時驗證成功
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"
      When 系統驗證更新全域樣式輸入，globalStylesId "GS-001"，styles 為 null
      Then 操作成功

  Rule: 前置（參數）- settings 為選填 nullable 物件

    Example: settings 為 null 時驗證成功
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"
      When 系統驗證更新全域樣式輸入，globalStylesId "GS-001"，settings 為 null
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 全域樣式存在且輸入合法時驗證成功

    Example: 提供 styles 驗證成功
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"
      When 系統驗證更新全域樣式輸入，globalStylesId "GS-001"，styles color background "#000000"
      Then 操作成功

    Example: 提供 settings 驗證成功
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"
      When 系統驗證更新全域樣式輸入，globalStylesId "GS-001"，settings color palette "custom"
      Then 操作成功

    Example: 同時提供 styles 與 settings 驗證成功
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"
      When 系統驗證更新全域樣式輸入，globalStylesId "GS-001"，styles color background "#000000"，settings color palette "custom"
      Then 操作成功
