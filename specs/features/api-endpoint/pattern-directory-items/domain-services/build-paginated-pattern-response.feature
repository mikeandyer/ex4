Feature: BuildPaginatedPatternResponse

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- per_page 與 page 為選填

    Example: 未指定分頁參數時使用預設值
      Given 外部佈景模式目錄有 5 筆模式
      When 系統對佈景模式集合進行分頁
      Then 操作成功
      And 查詢結果應包含 5 筆模式

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- per_page 預設為 10

    Example: 未指定 per_page 時預設取 10 筆
      Given 外部佈景模式目錄有 15 筆模式
      When 系統對佈景模式集合進行分頁
      Then 操作成功
      And 查詢結果應包含 10 筆模式

  Rule: 後置（狀態）- page 預設為 1

    Example: 未指定 page 時預設取第 1 頁
      Given 外部佈景模式目錄有 15 筆模式
      When 系統對佈景模式集合進行分頁
      Then 操作成功
      And 查詢結果應為第 1 頁的模式

  Rule: 後置（狀態）- 指定 offset 時跳過前 N 筆

    Example: offset 為 5 時跳過前 5 筆
      Given 外部佈景模式目錄有 15 筆模式
      When 系統對佈景模式集合進行分頁，per_page 5，offset 5
      Then 操作成功
      And 查詢結果應包含 5 筆模式
      And 查詢結果應從第 6 筆開始

  Rule: 後置（狀態）- 回應應包含總筆數與總頁數

    Example: 總筆數與總頁數正確計算
      Given 外部佈景模式目錄有 25 筆模式
      When 系統對佈景模式集合進行分頁，per_page 10
      Then 操作成功
      And 查詢結果的總筆數應為 25
      And 查詢結果的總頁數應為 3

  Rule: 後置（狀態）- 超出頁碼範圍時回傳空列表

    Example: 頁碼超出範圍
      Given 外部佈景模式目錄有 5 筆模式
      When 系統對佈景模式集合進行分頁，per_page 10，page 2
      Then 操作成功
      And 查詢結果應為空列表
