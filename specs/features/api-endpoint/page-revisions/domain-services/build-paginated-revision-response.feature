Feature: BuildPaginatedRevisionResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有 5 筆修訂版本
      When 系統對頁面修訂版本集合進行分頁，per_page 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- per_page 預設為 10

    Example: 未指定 per_page 時預設取 10 筆
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有 15 筆修訂版本
      When 系統對頁面修訂版本集合進行分頁
      Then 操作成功
      And 查詢結果應包含 10 筆修訂版本

  Rule: 後置（狀態）- page 預設為 1

    Example: 未指定 page 時預設取第 1 頁
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有 15 筆修訂版本
      When 系統對頁面修訂版本集合進行分頁
      Then 操作成功
      And 查詢結果應為第 1 頁的修訂版本

  Rule: 後置（狀態）- 指定 offset 時跳過前 N 筆

    Example: offset 為 5 時跳過前 5 筆
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有 15 筆修訂版本
      When 系統對頁面修訂版本集合進行分頁，per_page 5，offset 5
      Then 操作成功
      And 查詢結果應包含 5 筆修訂版本
      And 查詢結果應從第 6 筆開始

  Rule: 後置（狀態）- 回應應包含總筆數與總頁數

    Example: 總筆數與總頁數正確計算
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有 25 筆修訂版本
      When 系統對頁面修訂版本集合進行分頁，per_page 10
      Then 操作成功
      And 查詢結果的總筆數應為 25
      And 查詢結果的總頁數應為 3

  Rule: 後置（狀態）- view context 回傳 rendered 欄位

    Example: view context 回傳 title rendered、content rendered、excerpt rendered
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     | title    | content       | excerpt     |
        | REV-001 | About Us | <p>Hello</p>  | Brief intro |
      When 系統對頁面修訂版本集合進行分頁，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含 title rendered
      And 查詢結果第 1 筆應包含 content rendered
      And 查詢結果第 1 筆應包含 excerpt rendered
      And 查詢結果第 1 筆應包含 date_gmt
      And 查詢結果第 1 筆應包含 modified
      And 查詢結果第 1 筆應包含 guid

  Rule: 後置（狀態）- edit context 額外回傳 raw 欄位

    Example: edit context 回傳 title raw、content raw、excerpt raw
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     | title    | content       | excerpt     |
        | REV-001 | About Us | <p>Hello</p>  | Brief intro |
      When 系統對頁面修訂版本集合進行分頁，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆應包含 title raw
      And 查詢結果第 1 筆應包含 content raw
      And 查詢結果第 1 筆應包含 excerpt raw

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 僅回傳 id、author、date、parent、slug、title rendered、excerpt rendered
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有以下修訂版本：
        | key     | title    |
        | REV-001 | About Us |
      When 系統對頁面修訂版本集合進行分頁，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含 id
      And 查詢結果第 1 筆應包含 author
      And 查詢結果第 1 筆應包含 date
      And 查詢結果第 1 筆應包含 parent
      And 查詢結果第 1 筆應包含 slug
      And 查詢結果第 1 筆應包含 title rendered
      And 查詢結果第 1 筆應包含 excerpt rendered
      And 查詢結果第 1 筆不應包含 content
      And 查詢結果第 1 筆不應包含 date_gmt
      And 查詢結果第 1 筆不應包含 guid
