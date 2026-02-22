Feature: BuildPaginatedNavigationResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      Given 系統中有 5 筆導航
      When 系統對導航集合進行分頁，per_page 101
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- per_page 預設為 10

    Example: 未指定 per_page 時預設取 10 筆
      Given 系統中有 15 筆導航
      When 系統對導航集合進行分頁
      Then 操作成功
      And 查詢結果應包含 10 筆導航

  Rule: 後置（狀態）- page 預設為 1

    Example: 未指定 page 時預設取第 1 頁
      Given 系統中有 15 筆導航
      When 系統對導航集合進行分頁
      Then 操作成功
      And 查詢結果應為第 1 頁的導航

  Rule: 後置（狀態）- 指定 offset 時跳過前 N 筆

    Example: offset 為 5 時跳過前 5 筆
      Given 系統中有 15 筆導航
      When 系統對導航集合進行分頁，per_page 5，offset 5
      Then 操作成功
      And 查詢結果應包含 5 筆導航
      And 查詢結果應從第 6 筆開始

  Rule: 後置（狀態）- 回應應包含總筆數與總頁數

    Example: 總筆數與總頁數正確計算
      Given 系統中有 25 筆導航
      When 系統對導航集合進行分頁，per_page 10
      Then 操作成功
      And 查詢結果的總筆數應為 25
      And 查詢結果的總頁數應為 3

  Rule: 後置（狀態）- view context 回傳 rendered 欄位不含 raw

    Example: view context 每個導航回傳 rendered 欄位
      Given 系統中有以下導航：
        | key     | title     | status  |
        | NAV-001 | Main Menu | publish |
      When 系統對導航集合進行分頁，context "view"
      Then 操作成功
      And 查詢結果第 1 筆應包含 title rendered
      And 查詢結果第 1 筆不應包含 title raw

  Rule: 後置（狀態）- edit context 回傳所有欄位含 raw

    Example: edit context 每個導航回傳 raw 欄位
      Given 系統中有以下導航：
        | key     | title     | status  |
        | NAV-001 | Main Menu | publish |
      When 系統對導航集合進行分頁，context "edit"
      Then 操作成功
      And 查詢結果第 1 筆應包含 title rendered
      And 查詢結果第 1 筆應包含 title raw

  Rule: 後置（狀態）- embed context 僅回傳精簡欄位

    Example: embed context 每個導航回傳精簡欄位
      Given 系統中有以下導航：
        | key     | title     | status  |
        | NAV-001 | Main Menu | publish |
      When 系統對導航集合進行分頁，context "embed"
      Then 操作成功
      And 查詢結果第 1 筆應包含 id
      And 查詢結果第 1 筆應包含 title rendered
      And 查詢結果第 1 筆應包含 slug
      And 查詢結果第 1 筆應包含 date
      And 查詢結果第 1 筆應包含 type
      And 查詢結果第 1 筆不應包含 content

  Rule: 後置（狀態）- 導航的 type 應固定為 wp_navigation

    Example: 列表中每個導航的 type 為 wp_navigation
      Given 系統中有以下導航：
        | key     | title     | status  |
        | NAV-001 | Main Menu | publish |
      When 系統對導航集合進行分頁，context "view"
      Then 操作成功
      And 查詢結果第 1 筆的 type 應為 "wp_navigation"
