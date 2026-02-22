Feature: ExecuteBackgroundUpdatesTest

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無輸入參數限制

    Example: 執行背景更新健康檢查
      When 系統執行背景更新健康檢查
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳結果應包含 test 欄位且值為 background_updates

    Example: test 欄位為 background_updates
      When 系統執行背景更新健康檢查
      Then 操作成功
      And 查詢結果的 test 應為 "background_updates"

  Rule: 後置（狀態）- 回傳結果應包含 label、status、description、badge、actions 欄位

    Example: 回傳完整測試結果結構
      When 系統執行背景更新健康檢查
      Then 操作成功
      And 查詢結果應包含欄位 "label"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "badge"
      And 查詢結果應包含欄位 "actions"

  Rule: 後置（狀態）- 自動更新功能正常時 status 應為 good

    Example: 自動更新正常時狀態為 good
      Given 系統的自動更新功能正常運作
      When 系統執行背景更新健康檢查
      Then 操作成功
      And 查詢結果的 status 應為 "good"

  Rule: 後置（狀態）- 自動更新功能存在可改善項目時 status 應為 recommended

    Example: 自動更新有可改善項目時狀態為 recommended
      Given 系統的自動更新功能存在可改善項目
      When 系統執行背景更新健康檢查
      Then 操作成功
      And 查詢結果的 status 應為 "recommended"

  Rule: 後置（狀態）- 自動更新功能存在嚴重問題時 status 應為 critical

    Example: 自動更新有嚴重問題時狀態為 critical
      Given 系統的自動更新功能存在嚴重問題
      When 系統執行背景更新健康檢查
      Then 操作成功
      And 查詢結果的 status 應為 "critical"

  Rule: 後置（狀態）- badge 應包含 label 與 color

    Example: badge 結構正確
      When 系統執行背景更新健康檢查
      Then 操作成功
      And 查詢結果的 badge 應包含欄位 "label"
      And 查詢結果的 badge 應包含欄位 "color"
