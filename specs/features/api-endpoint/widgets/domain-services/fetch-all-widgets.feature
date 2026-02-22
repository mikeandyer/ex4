Feature: FetchAllWidgets

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有以下小工具：
      | id       | id_base | sidebar              |
      | text-2   | text    | sidebar-1            |
      | search-3 | search  | sidebar-1            |
      | text-4   | text    | sidebar-2            |
      | calendar-1| calendar| wp_inactive_widgets |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- sidebar 與 context 為可選篩選參數

    Example: 不提供任何篩選時回傳所有小工具
      When 系統取得所有小工具，context "view"
      Then 操作成功
      And 查詢結果應包含 4 筆小工具

  Rule: 前置（參數）- context 若提供必須為 view、edit 或 embed 之一

    Example: context 為無效值時操作失敗
      When 系統取得所有小工具，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 sidebar 時結果應僅包含該側邊欄中的小工具

    Example: 篩選 sidebar-1 的小工具
      When 系統取得所有小工具，sidebar "sidebar-1"，context "view"
      Then 操作成功
      And 查詢結果應包含 2 筆小工具
      And 查詢結果應包含小工具 "text-2"
      And 查詢結果應包含小工具 "search-3"

  Rule: 後置（狀態）- wp_inactive_widgets 應被視為一般側邊欄可作為篩選目標

    Example: 篩選停用區的小工具
      When 系統取得所有小工具，sidebar "wp_inactive_widgets"，context "view"
      Then 操作成功
      And 查詢結果應包含 1 筆小工具
      And 查詢結果應包含小工具 "calendar-1"

  Rule: 後置（狀態）- 無符合條件的小工具時應回傳空陣列

    Example: 篩選不存在的 sidebar 回傳空陣列
      When 系統取得所有小工具，sidebar "sidebar-999"，context "view"
      Then 操作成功
      And 查詢結果應包含 0 筆小工具

  Rule: 後置（狀態）- view context 應回傳基本欄位

    Example: view context 回傳基本欄位
      When 系統取得所有小工具，context "view"
      Then 操作成功
      And 查詢結果中每筆應包含欄位 "id"
      And 查詢結果中每筆應包含欄位 "id_base"
      And 查詢結果中每筆應包含欄位 "sidebar"
      And 查詢結果中每筆應包含欄位 "rendered"

  Rule: 後置（狀態）- edit context 應回傳完整欄位

    Example: edit context 回傳含 instance 的完整欄位
      When 系統取得所有小工具，context "edit"
      Then 操作成功
      And 查詢結果中每筆應包含欄位 "id"
      And 查詢結果中每筆應包含欄位 "id_base"
      And 查詢結果中每筆應包含欄位 "sidebar"
      And 查詢結果中每筆應包含欄位 "rendered"
      And 查詢結果中每筆應包含欄位 "instance"

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 回傳精簡欄位
      When 系統取得所有小工具，context "embed"
      Then 操作成功
      And 查詢結果中每筆應包含欄位 "id"
      And 查詢結果中每筆應包含欄位 "id_base"
      And 查詢結果中每筆應包含欄位 "sidebar"
      And 查詢結果中每筆不應包含欄位 "rendered"
      And 查詢結果中每筆不應包含欄位 "instance"
