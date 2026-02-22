Feature: FetchWidgetById

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有以下小工具：
      | id     | id_base | sidebar   | rendered                    |
      | text-2 | text    | sidebar-1 | <div>Hello World</div>      |
      | search-3| search | sidebar-2 | <form><input type="text"/></form> |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 指定的小工具必須存在

    Example: 小工具不存在時操作失敗
      When 系統取得小工具 "text-999"，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "widget not found"

  Rule: 前置（參數）- widget_id 為必填

    Example: 未提供 widget_id 時操作失敗
      When 系統取得小工具，widget_id 未提供，context "view"
      Then 操作失敗

  Rule: 前置（參數）- context 若提供必須為 view、edit 或 embed 之一

    Example: context 為無效值時操作失敗
      When 系統取得小工具 "text-2"，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳基本欄位

    Example: view context 回傳基本欄位
      When 系統取得小工具 "text-2"，context "view"
      Then 操作成功
      And 查詢結果的 id 應為 "text-2"
      And 查詢結果的 id_base 應為 "text"
      And 查詢結果的 sidebar 應為 "sidebar-1"
      And 查詢結果應包含欄位 "rendered"
      And 查詢結果不應包含欄位 "rendered_form"
      And 查詢結果不應包含欄位 "instance"

  Rule: 後置（狀態）- edit context 應回傳完整欄位

    Example: edit context 回傳完整欄位含 instance 與 rendered_form
      When 系統取得小工具 "text-2"，context "edit"
      Then 操作成功
      And 查詢結果的 id 應為 "text-2"
      And 查詢結果應包含欄位 "rendered"
      And 查詢結果應包含欄位 "rendered_form"
      And 查詢結果應包含欄位 "instance"

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      When 系統取得小工具 "text-2"，context "embed"
      Then 操作成功
      And 查詢結果的 id 應為 "text-2"
      And 查詢結果的 id_base 應為 "text"
      And 查詢結果的 sidebar 應為 "sidebar-1"
      And 查詢結果不應包含欄位 "rendered"
      And 查詢結果不應包含欄位 "rendered_form"
      And 查詢結果不應包含欄位 "instance"
