Feature: CalculateDirectorySizes

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無輸入參數限制

    Example: 執行目錄大小計算
      When 系統計算各目錄磁碟使用量
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳結果應包含所有目錄大小項目

    Example: 回傳包含所有目錄項目
      Given 系統各目錄大小如下：
        | directory      | size      | debug      |
        | wordpress_size | 52428800  | 50.00 MB   |
        | uploads_size   | 104857600 | 100.00 MB  |
        | themes_size    | 10485760  | 10.00 MB   |
        | plugins_size   | 20971520  | 20.00 MB   |
        | database_size  | 5242880   | 5.00 MB    |
      When 系統計算各目錄磁碟使用量
      Then 操作成功
      And 查詢結果應包含欄位 "wordpress_size"
      And 查詢結果應包含欄位 "uploads_size"
      And 查詢結果應包含欄位 "themes_size"
      And 查詢結果應包含欄位 "plugins_size"
      And 查詢結果應包含欄位 "database_size"
      And 查詢結果應包含欄位 "total_size"

  Rule: 後置（狀態）- 每個項目應包含 size 與 debug 欄位

    Example: 每個目錄項目含 size 與 debug
      Given 系統各目錄大小如下：
        | directory      | size      | debug      |
        | wordpress_size | 52428800  | 50.00 MB   |
        | uploads_size   | 104857600 | 100.00 MB  |
        | themes_size    | 10485760  | 10.00 MB   |
        | plugins_size   | 20971520  | 20.00 MB   |
        | database_size  | 5242880   | 5.00 MB    |
      When 系統計算各目錄磁碟使用量
      Then 操作成功
      And 查詢結果的 wordpress_size 的 size 應為 52428800
      And 查詢結果的 wordpress_size 的 debug 應為 "50.00 MB"
      And 查詢結果的 uploads_size 的 size 應為 104857600
      And 查詢結果的 uploads_size 的 debug 應為 "100.00 MB"

  Rule: 後置（狀態）- total_size 應為其他所有項目的加總

    Example: total_size 為各目錄加總
      Given 系統各目錄大小如下：
        | directory      | size      | debug      |
        | wordpress_size | 52428800  | 50.00 MB   |
        | uploads_size   | 104857600 | 100.00 MB  |
        | themes_size    | 10485760  | 10.00 MB   |
        | plugins_size   | 20971520  | 20.00 MB   |
        | database_size  | 5242880   | 5.00 MB    |
      When 系統計算各目錄磁碟使用量
      Then 操作成功
      And 查詢結果的 total_size 的 size 應為 193986560
      And 查詢結果的 total_size 的 debug 應為 "185.00 MB"
