Feature: FilterFallbackByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 必須為 view、edit 或 embed 之一

    Example: 無效的 context 時操作失敗
      When 系統以 "invalid" context 過濾備用導覽選單的回應欄位
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 回傳 id 欄位

    Example: view context 回傳 id
      Given 備用導覽選單查詢結果的 id 為 "NAV-001"
      When 系統以 "view" context 過濾備用導覽選單的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"

  Rule: 後置（狀態）- edit context 回傳 id 欄位

    Example: edit context 回傳 id
      Given 備用導覽選單查詢結果的 id 為 "NAV-001"
      When 系統以 "edit" context 過濾備用導覽選單的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"

  Rule: 後置（狀態）- embed context 回傳 id 欄位

    Example: embed context 回傳 id
      Given 備用導覽選單查詢結果的 id 為 "NAV-001"
      When 系統以 "embed" context 過濾備用導覽選單的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
