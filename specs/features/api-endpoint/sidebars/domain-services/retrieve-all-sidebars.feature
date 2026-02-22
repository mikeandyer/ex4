Feature: RetrieveAllSidebars

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 若提供必須為 view、edit 或 embed

    Example: context 為無效值時操作失敗
      When 系統取得所有側邊欄，requester_id "Alice"，requester_role "ADMINISTRATOR"，context "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 不支援分頁一律回傳所有已註冊的側邊欄

    Example: 回傳所有已註冊側邊欄
      Given 系統中有以下已註冊側邊欄：
        | id        | name       | description      | status   |
        | sidebar-1 | Primary    | Main sidebar     | active   |
        | sidebar-2 | Footer     | Footer sidebar   | inactive |
      When 系統取得所有側邊欄，requester_id "Alice"，requester_role "ADMINISTRATOR"，context "view"
      Then 操作成功
      And 查詢結果應包含 2 筆側邊欄

  Rule: 後置（狀態）- 若無已註冊側邊欄應回傳空陣列

    Example: 無側邊欄時回傳空陣列
      Given 系統中無已註冊側邊欄
      When 系統取得所有側邊欄，requester_id "Alice"，requester_role "ADMINISTRATOR"，context "view"
      Then 操作成功
      And 查詢結果應為空陣列

  Rule: 後置（狀態）- view 或 edit context 應回傳完整欄位

    Example: view context 回傳完整欄位
      Given 系統中有以下已註冊側邊欄：
        | id        | name    | description  | class      | before_widget       | after_widget | before_title | after_title | status | widgets              |
        | sidebar-1 | Primary | Main sidebar | widget-area | <div class="widget"> | </div>       | <h2>         | </h2>       | active | ["widget-1","widget-2"] |
      When 系統取得所有側邊欄，requester_id "Alice"，requester_role "ADMINISTRATOR"，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含以下欄位：
        | field         | value        |
        | id            | sidebar-1    |
        | name          | Primary      |
        | description   | Main sidebar |
        | status        | active       |

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳 id 與 name
      Given 系統中有以下已註冊側邊欄：
        | id        | name    | description  | status |
        | sidebar-1 | Primary | Main sidebar | active |
      When 系統取得所有側邊欄，requester_id "Alice"，requester_role "ADMINISTRATOR"，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含以下欄位：
        | field | value     |
        | id    | sidebar-1 |
        | name  | Primary   |
      And 查詢結果第 1 筆不應包含欄位 "description"
      And 查詢結果第 1 筆不應包含欄位 "status"
