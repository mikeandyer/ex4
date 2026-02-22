Feature: ExecuteDotorgCommunicationTest

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無輸入參數限制

    Example: 執行 dotorg 通訊健康檢查
      When 系統執行 dotorg 通訊健康檢查
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳結果應包含 test 欄位且值為 dotorg_communication

    Example: test 欄位為 dotorg_communication
      When 系統執行 dotorg 通訊健康檢查
      Then 操作成功
      And 查詢結果的 test 應為 "dotorg_communication"

  Rule: 後置（狀態）- 回傳結果應包含 label、status、description、badge、actions 欄位

    Example: 回傳完整測試結果結構
      When 系統執行 dotorg 通訊健康檢查
      Then 操作成功
      And 查詢結果應包含欄位 "label"
      And 查詢結果應包含欄位 "status"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "badge"
      And 查詢結果應包含欄位 "actions"

  Rule: 後置（狀態）- 通訊正常時 status 應為 good

    Example: 通訊正常時狀態為 good
      Given 系統可正常與外部更新服務通訊
      When 系統執行 dotorg 通訊健康檢查
      Then 操作成功
      And 查詢結果的 status 應為 "good"

  Rule: 後置（狀態）- 通訊存在問題時 status 應為 critical

    Example: 通訊失敗時狀態為 critical
      Given 系統無法與外部更新服務通訊
      When 系統執行 dotorg 通訊健康檢查
      Then 操作成功
      And 查詢結果的 status 應為 "critical"

  Rule: 後置（狀態）- badge 應包含 label 與 color

    Example: badge 結構正確
      When 系統執行 dotorg 通訊健康檢查
      Then 操作成功
      And 查詢結果的 badge 應包含欄位 "label"
      And 查詢結果的 badge 應包含欄位 "color"
