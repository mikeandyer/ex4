Feature: FetchAllWidgetTypes

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有以下已註冊小工具類型：
      | id       | name     | description         | is_multi | classname      |
      | text     | Text     | 任意文字或 HTML     | true     | widget_text    |
      | calendar | Calendar | 顯示行事曆          | false    | widget_calendar|
      | search   | Search   | 搜尋表單            | true     | widget_search  |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 若提供必須為 edit 或 embed 之一

    Example: context 為無效值時操作失敗
      When 系統取得所有小工具類型，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 應回傳所有已註冊的小工具類型

    Example: 回傳所有小工具類型
      When 系統取得所有小工具類型，context "edit"
      Then 操作成功
      And 查詢結果應包含 3 筆小工具類型

  Rule: 後置（狀態）- edit context 應回傳完整欄位

    Example: edit context 回傳完整欄位
      When 系統取得所有小工具類型，context "edit"
      Then 操作成功
      And 查詢結果中每筆應包含欄位 "id"
      And 查詢結果中每筆應包含欄位 "name"
      And 查詢結果中每筆應包含欄位 "description"
      And 查詢結果中每筆應包含欄位 "is_multi"
      And 查詢結果中每筆應包含欄位 "classname"

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      When 系統取得所有小工具類型，context "embed"
      Then 操作成功
      And 查詢結果中每筆應包含欄位 "id"
      And 查詢結果中每筆應包含欄位 "name"
      And 查詢結果中每筆不應包含欄位 "description"
      And 查詢結果中每筆不應包含欄位 "is_multi"
      And 查詢結果中每筆不應包含欄位 "classname"

  Rule: 後置（狀態）- 不支援分頁應一律回傳所有結果

    Example: 不分頁回傳全部
      When 系統取得所有小工具類型，context "edit"
      Then 操作成功
      And 查詢結果應包含 3 筆小工具類型
