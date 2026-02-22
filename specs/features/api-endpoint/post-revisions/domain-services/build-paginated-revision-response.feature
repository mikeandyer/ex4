Feature: BuildPaginatedRevisionResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- perPage 不得超過 100

    Example: perPage 超過 100 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "Edit"
      When 系統對修訂版本集合執行分頁，revisionIds ["REV-001"]，perPage 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  Rule: 前置（參數）- orderby 必須為 date、id、slug、include、relevance、include_slugs、title 之一

    Example: 無效的 orderby 值操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "Edit"
      When 系統對修訂版本集合執行分頁，revisionIds ["REV-001"]，orderby "invalid"
      Then 操作失敗

  Rule: 前置（參數）- order 必須為 asc 或 desc

    Example: 無效的 order 值操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "Edit"
      When 系統對修訂版本集合執行分頁，revisionIds ["REV-001"]，order "invalid"
      Then 操作失敗

  Rule: 前置（參數）- context 若提供必須為 view、edit、embed 之一

    Example: 無效的 context 值操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "Edit"
      When 系統對修訂版本集合執行分頁，revisionIds ["REV-001"]，context "invalid"
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- perPage 預設為 10 且 page 預設為 1

    Example: 未指定分頁參數時使用預設值
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有 15 筆修訂版本
      When 系統對修訂版本集合執行分頁
      Then 操作成功
      And 查詢結果應有 10 筆

  Rule: 後置（狀態）- 指定 offset 時應跳過前 N 筆後再依 perPage 取筆

    Example: offset 跳過前 5 筆
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有 15 筆修訂版本
      When 系統對修訂版本集合執行分頁，perPage 10，offset 5
      Then 操作成功
      And 查詢結果應有 10 筆

  Rule: 後置（狀態）- orderby 為 date 時應依建立日期排序

    Example: 依日期降序排列
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，date "2025-01-01T10:00:00"
      And 文章 "POST-001" 有修訂版本 "REV-002"，date "2025-01-02T10:00:00"
      When 系統對修訂版本集合執行分頁，revisionIds ["REV-001", "REV-002"]，orderby "date"，order "desc"
      Then 操作成功
      And 查詢結果第 1 筆的 id 應為 "REV-002"
      And 查詢結果第 2 筆的 id 應為 "REV-001"

  Rule: 後置（狀態）- 回應應包含符合條件的修訂版本總筆數與總頁數

    Example: 總筆數與總頁數正確計算
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有 25 筆修訂版本
      When 系統對修訂版本集合執行分頁，perPage 10，page 1
      Then 操作成功
      And 查詢結果總筆數應為 25
      And 查詢結果總頁數應為 3

  Rule: 後置（狀態）- 無修訂版本時應回傳空列表

    Example: 無修訂版本回傳空列表
      When 系統對修訂版本集合執行分頁，revisionIds []
      Then 操作成功
      And 查詢結果應為空陣列

  Rule: 後置（狀態）- view context 應回傳 rendered 欄位

    Example: view context 回傳修訂版本基本資訊
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "My Post"，content "Hello World"
      When 系統對修訂版本集合執行分頁，revisionIds ["REV-001"]，context "view"
      Then 操作成功
      And 查詢結果第 1 筆的 id 應為 "REV-001"
      And 查詢結果第 1 筆應包含 title rendered 欄位
      And 查詢結果第 1 筆應包含 content rendered 欄位

  Rule: 後置（狀態）- edit context 應回傳所有欄位含 raw

    Example: edit context 回傳含 raw 的完整資訊
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "My Post"
      When 系統對修訂版本集合執行分頁，revisionIds ["REV-001"]，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆應包含 title raw 欄位
      And 查詢結果第 1 筆應包含 content raw 欄位
      And 查詢結果第 1 筆應包含 excerpt raw 欄位

  Rule: 後置（狀態）- embed context 應僅回傳精簡欄位

    Example: embed context 僅回傳精簡欄位
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 文章 "POST-001" 有修訂版本 "REV-001"，title "My Post"
      When 系統對修訂版本集合執行分頁，revisionIds ["REV-001"]，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆的 id 應為 "REV-001"
      And 查詢結果第 1 筆應包含 title rendered 欄位
      And 查詢結果第 1 筆不應包含 content 欄位
