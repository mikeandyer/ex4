Feature: FetchWidgetTypeById

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有以下已註冊小工具類型：
      | id       | name     | description         | is_multi | classname      |
      | text     | Text     | 任意文字或 HTML     | true     | widget_text    |
      | calendar | Calendar | 顯示行事曆          | false    | widget_calendar|

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 指定的小工具類型必須為已註冊

    Example: 小工具類型不存在時操作失敗
      When 系統取得小工具類型 "nonexistent"，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "widget type not found"

  Rule: 前置（參數）- widget_type_id 為必填

    Example: 未提供 widget_type_id 時操作失敗
      When 系統取得小工具類型，widget_type_id 未提供，context "edit"
      Then 操作失敗

  Rule: 前置（參數）- context 若提供必須為 edit 或 embed 之一

    Example: context 為無效值時操作失敗
      When 系統取得小工具類型 "text"，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- edit context 應回傳完整欄位

    Example: edit context 回傳完整欄位
      When 系統取得小工具類型 "text"，context "edit"
      Then 操作成功
      And 查詢結果的 id 應為 "text"
      And 查詢結果的 name 應為 "Text"
      And 查詢結果的 description 應為 "任意文字或 HTML"
      And 查詢結果的 is_multi 應為 true
      And 查詢結果的 classname 應為 "widget_text"

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      When 系統取得小工具類型 "calendar"，context "embed"
      Then 操作成功
      And 查詢結果的 id 應為 "calendar"
      And 查詢結果的 name 應為 "Calendar"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "is_multi"
      And 查詢結果不應包含欄位 "classname"
