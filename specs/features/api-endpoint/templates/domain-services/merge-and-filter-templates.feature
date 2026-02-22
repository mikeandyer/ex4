Feature: MergeAndFilterTemplates

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- wp_id 為可選篩選條件

    Example: 指定 wp_id 時僅回傳該資料庫 ID 的範本
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 系統中有範本 "TPL-002"，id "mytheme//single"，wp_id 60
      When 系統查詢合併後的範本列表，wp_id 50
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 id 應為 "mytheme//index"

  Rule: 前置（參數）- area 為可選篩選條件

    Example: 指定 area 時僅回傳該區域的範本
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，area "content"
      And 系統中有範本 "TPL-002"，id "mytheme//archive"，area "archive"
      When 系統查詢合併後的範本列表，area "content"
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 id 應為 "mytheme//index"

  Rule: 前置（參數）- post_type 為可選篩選條件

    Example: 指定 post_type 時僅回傳適用於該文章類型的範本
      Given 系統中有範本 "TPL-001"，id "mytheme//single"，post_type "post"
      And 系統中有範本 "TPL-002"，id "mytheme//page"，post_type "page"
      When 系統查詢合併後的範本列表，post_type "post"
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 id 應為 "mytheme//single"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 列表包含所有來源的範本且不重複

    Example: 合併資料庫與主題檔案範本
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，source "custom"
      And 系統中有主題檔案範本 "mytheme//single"
      When 系統查詢合併後的範本列表
      Then 操作成功
      And 查詢結果的筆數應為 2

  Rule: 後置（狀態）- 資料庫記錄覆蓋同 slug 的主題檔案記錄

    Example: 資料庫記錄優先於同 slug 主題檔案
      Given 系統中有主題檔案範本 "mytheme//index"
      And 系統中有範本 "TPL-001"，id "mytheme//index"，source "custom"，title "Custom Index"
      When 系統查詢合併後的範本列表
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 source 應為 "custom"

  Rule: 後置（狀態）- 每個範本包含 source 欄位標明來源

    Example: 來源欄位正確標示
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，source "custom"
      And 系統中有主題檔案範本 "mytheme//single"
      When 系統查詢合併後的範本列表
      Then 操作成功
      And 查詢結果中 id 為 "mytheme//index" 的 source 應為 "custom"
      And 查詢結果中 id 為 "mytheme//single" 的 source 應為 "theme"

  Rule: 後置（狀態）- 若指定篩選條件但無符合結果則回傳空陣列

    Example: 無符合篩選條件的範本時回傳空陣列
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，area "content"
      When 系統查詢合併後的範本列表，area "nonexistent"
      Then 操作成功
      And 查詢結果的筆數應為 0
