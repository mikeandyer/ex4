Feature: RetrieveAllPatterns

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無參數需求

    Example: 不帶任何參數直接呼叫
      When 系統取得所有已註冊的區塊模式
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 應回傳所有已註冊的區塊模式包含完整欄位

    Example: 回傳區塊模式包含所有欄位
      Given 系統中已註冊以下區塊模式：
        | name                | title          | description           | content                                        | viewport_width | inserter | categories | keywords | block_types | post_types | template_types | source |
        | core/query-standard | Query Standard | A standard query loop | <!-- wp:query {"queryId":1} /-->               | 1200           | true     | query      | posts    | core/query  | post       |                | core   |
      When 系統取得所有已註冊的區塊模式
      Then 操作成功
      And 查詢結果應包含 1 筆區塊模式
      And 查詢結果第 1 筆的 name 應為 "core/query-standard"
      And 查詢結果第 1 筆的 title 應為 "Query Standard"
      And 查詢結果第 1 筆的 description 應為 "A standard query loop"
      And 查詢結果第 1 筆的 content 不為空
      And 查詢結果第 1 筆的 viewport_width 應為 1200
      And 查詢結果第 1 筆的 source 應為 "core"

  Rule: 後置（狀態）- inserter 為 false 的模式仍包含在回傳結果中

    Example: inserter 為 false 的模式仍回傳
      Given 系統中已註冊以下區塊模式：
        | name                     | title        | inserter |
        | core/query-standard      | Query Standard | true     |
        | core/hidden-pattern      | Hidden Pattern | false    |
      When 系統取得所有已註冊的區塊模式
      Then 操作成功
      And 查詢結果應包含 2 筆區塊模式
      And 查詢結果第 2 筆的 name 應為 "core/hidden-pattern"
      And 查詢結果第 2 筆的 inserter 應為 false

  Rule: 後置（狀態）- 無已註冊區塊模式時回傳空陣列

    Example: 系統中無已註冊的區塊模式
      Given 系統中無已註冊的區塊模式
      When 系統取得所有已註冊的區塊模式
      Then 操作成功
      And 查詢結果應包含 0 筆區塊模式

  Rule: 後置（狀態）- 不支援分頁應一次回傳全部

    Example: 多筆模式一次全部回傳
      Given 系統中已註冊以下區塊模式：
        | name                     | title            |
        | core/query-standard      | Query Standard   |
        | core/social-links-shared | Social Links     |
        | theme/hero-banner        | Hero Banner      |
      When 系統取得所有已註冊的區塊模式
      Then 操作成功
      And 查詢結果應包含 3 筆區塊模式
