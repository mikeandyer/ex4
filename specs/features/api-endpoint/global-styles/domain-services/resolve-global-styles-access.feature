Feature: ResolveGlobalStylesAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- globalStylesId 對應的全域樣式必須存在

    Example: 全域樣式不存在時操作失敗
      When 系統查詢全域樣式 "GS-NONEXISTENT" 的存取權限，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  Rule: 前置（參數）- context 必須為 view 或 edit 之一

    Example: 不支援的 context 值操作失敗
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"
      When 系統查詢全域樣式 "GS-001" 的存取權限，context "embed"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context parameter"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳基本欄位

    Example: view context 回傳全域樣式資料
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"，styles color background "#ffffff"，settings color palette "default"
      When 系統查詢全域樣式 "GS-001" 的存取權限，context "view"
      Then 操作成功
      And 查詢結果的 id 應為 "GS-001"
      And 查詢結果應包含 title 欄位
      And 查詢結果應包含 styles 欄位
      And 查詢結果應包含 settings 欄位

  Rule: 後置（狀態）- edit context 回傳完整欄位含 title raw 值

    Example: edit context 回傳含 raw 值的完整資料
      Given 系統中有全域樣式 "GS-001"，title "Custom Styles"，styles color background "#ffffff"，settings color palette "default"
      When 系統查詢全域樣式 "GS-001" 的存取權限，context "edit"
      Then 操作成功
      And 查詢結果的 id 應為 "GS-001"
      And 查詢結果應包含 title.raw 欄位
      And 查詢結果應包含 styles 欄位
      And 查詢結果應包含 settings 欄位
