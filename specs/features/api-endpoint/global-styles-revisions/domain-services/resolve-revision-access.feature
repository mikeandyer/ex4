Feature: ResolveRevisionAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- parentId 對應的父全域樣式必須存在

    Example: 父全域樣式不存在時操作失敗
      When 系統查詢全域樣式修訂版本 "REV-001" 的存取權限，parentId "GS-NONEXISTENT"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  Rule: 前置（狀態）- revisionId 對應的修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有全域樣式 "GS-001"
      When 系統查詢全域樣式修訂版本 "REV-NONEXISTENT" 的存取權限，parentId "GS-001"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- 修訂版本的 parent 必須匹配 parentId

    Example: 修訂版本不屬於指定父全域樣式時操作失敗
      Given 系統中有全域樣式 "GS-001"
      And 系統中有全域樣式 "GS-002"
      And 全域樣式 "GS-002" 下有修訂版本 "REV-001"，作者 "Alice"
      When 系統查詢全域樣式修訂版本 "REV-001" 的存取權限，parentId "GS-001"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 不支援的 context 值操作失敗
      Given 系統中有全域樣式 "GS-001"
      And 全域樣式 "GS-001" 下有修訂版本 "REV-001"，作者 "Alice"
      When 系統查詢全域樣式修訂版本 "REV-001" 的存取權限，parentId "GS-001"，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context parameter"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳完整欄位

    Example: view context 回傳完整修訂版本資料
      Given 系統中有全域樣式 "GS-001"
      And 全域樣式 "GS-001" 下有修訂版本 "REV-001"，作者 "Alice"，settings color palette "blue"，styles color background "white"
      When 系統查詢全域樣式修訂版本 "REV-001" 的存取權限，parentId "GS-001"，context "view"
      Then 操作成功
      And 查詢結果的 id 應為 "REV-001"
      And 查詢結果的 parent 應為 "GS-001"
      And 查詢結果的 author 應為 "Alice"
      And 查詢結果應包含 date 欄位
      And 查詢結果應包含 settings 欄位
      And 查詢結果應包含 styles 欄位

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳 id、author、date
      Given 系統中有全域樣式 "GS-001"
      And 全域樣式 "GS-001" 下有修訂版本 "REV-001"，作者 "Alice"，settings color palette "blue"，styles color background "white"
      When 系統查詢全域樣式修訂版本 "REV-001" 的存取權限，parentId "GS-001"，context "embed"
      Then 操作成功
      And 查詢結果的 id 應為 "REV-001"
      And 查詢結果的 author 應為 "Alice"
      And 查詢結果應包含 date 欄位
      And 查詢結果不應包含 settings 欄位
      And 查詢結果不應包含 styles 欄位
