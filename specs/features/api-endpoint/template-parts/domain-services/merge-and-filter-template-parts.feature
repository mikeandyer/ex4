Feature: MergeAndFilterTemplateParts

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- area 為可選篩選條件

    Example: 指定 area 為 header 時僅回傳 header 區域的模板組件
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，area "header"
      And 系統中有模板組件 "TP-002"，id "mytheme//footer"，area "footer"
      When 系統查詢合併後的模板組件列表，area "header"
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 id 應為 "mytheme//header"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 列表包含所有來源的模板組件且不重複

    Example: 合併資料庫與主題檔案模板組件
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，source "custom"，area "header"
      And 系統中有主題檔案模板組件 "mytheme//footer"，area "footer"
      When 系統查詢合併後的模板組件列表
      Then 操作成功
      And 查詢結果的筆數應為 2

  Rule: 後置（狀態）- 資料庫記錄覆蓋同 slug 的主題檔案記錄

    Example: 資料庫記錄優先於同 slug 主題檔案
      Given 系統中有主題檔案模板組件 "mytheme//header"，area "header"
      And 系統中有模板組件 "TP-001"，id "mytheme//header"，source "custom"，area "header"，title "Custom Header"
      When 系統查詢合併後的模板組件列表
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 source 應為 "custom"

  Rule: 後置（狀態）- 若指定 area 但無符合結果則回傳空陣列

    Example: 無符合 area 的模板組件時回傳空陣列
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，area "header"
      When 系統查詢合併後的模板組件列表，area "sidebar"
      Then 操作成功
      And 查詢結果的筆數應為 0

  Rule: 後置（狀態）- 若無任何模板組件則回傳空陣列

    Example: 無模板組件時回傳空陣列
      When 系統查詢合併後的模板組件列表
      Then 操作成功
      And 查詢結果的筆數應為 0
