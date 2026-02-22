Feature: RetrieveAllPatternCategories

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無參數需求

    Example: 不帶任何參數直接呼叫
      When 系統取得所有已註冊的區塊模式分類
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 應回傳所有已註冊的區塊模式分類

    Example: 回傳所有已註冊的分類
      Given 系統中已註冊以下區塊模式分類：
        | name    | label   | description          |
        | buttons | Buttons | Button layout blocks |
        | columns | Columns | Column layout blocks |
        | text    | Text    |                      |
      When 系統取得所有已註冊的區塊模式分類
      Then 操作成功
      And 查詢結果應包含 3 筆區塊模式分類
      And 查詢結果第 1 筆的 name 應為 "buttons"
      And 查詢結果第 1 筆的 label 應為 "Buttons"
      And 查詢結果第 1 筆的 description 應為 "Button layout blocks"
      And 查詢結果第 2 筆的 name 應為 "columns"
      And 查詢結果第 3 筆的 name 應為 "text"

  Rule: 後置（狀態）- description 為可選欄位

    Example: 部分分類未提供 description
      Given 系統中已註冊以下區塊模式分類：
        | name    | label   | description |
        | text    | Text    |             |
      When 系統取得所有已註冊的區塊模式分類
      Then 操作成功
      And 查詢結果第 1 筆的 name 應為 "text"
      And 查詢結果第 1 筆的 description 應為空

  Rule: 後置（狀態）- 無已註冊分類時回傳空陣列

    Example: 系統中無已註冊的區塊模式分類
      Given 系統中無已註冊的區塊模式分類
      When 系統取得所有已註冊的區塊模式分類
      Then 操作成功
      And 查詢結果應包含 0 筆區塊模式分類

  Rule: 後置（狀態）- 回傳順序應依據註冊順序

    Example: 分類依註冊順序回傳
      Given 系統中依序註冊以下區塊模式分類：
        | name    | label   |
        | columns | Columns |
        | buttons | Buttons |
        | text    | Text    |
      When 系統取得所有已註冊的區塊模式分類
      Then 操作成功
      And 查詢結果第 1 筆的 name 應為 "columns"
      And 查詢結果第 2 筆的 name 應為 "buttons"
      And 查詢結果第 3 筆的 name 應為 "text"
