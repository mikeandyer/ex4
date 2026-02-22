Feature: ValidateSearchInput

  # ========== 前置條件 ==========

  Rule: 前置（參數）- term 為必填且不可為空字串

    Example: 未提供 term 時操作失敗
      When 系統驗證搜尋區塊目錄輸入參數，term ""，page 1，per_page 10
      Then 操作失敗
      And 錯誤訊息應為 "term parameter is required"

  Rule: 前置（參數）- page 必須為正整數且最小值為 1

    Example: page 為 0 時操作失敗
      When 系統驗證搜尋區塊目錄輸入參數，term "gallery"，page 0，per_page 10
      Then 操作失敗

    Example: page 為負數時操作失敗
      When 系統驗證搜尋區塊目錄輸入參數，term "gallery"，page -1，per_page 10
      Then 操作失敗

  Rule: 前置（參數）- per_page 必須為正整數且介於 1 至 100

    Example: per_page 為 0 時操作失敗
      When 系統驗證搜尋區塊目錄輸入參數，term "gallery"，page 1，per_page 0
      Then 操作失敗

    Example: per_page 超過 100 時操作失敗
      When 系統驗證搜尋區塊目錄輸入參數，term "gallery"，page 1，per_page 101
      Then 操作失敗

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統驗證搜尋區塊目錄輸入參數，term <term>，page <page>，per_page <per_page>
      Then 操作失敗

      Examples:
        | 缺少參數 | term      | page | per_page |
        | term     |           | 1    | 10       |

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法輸入參數驗證成功

    Example: 完整合法參數驗證成功
      When 系統驗證搜尋區塊目錄輸入參數，term "gallery"，page 1，per_page 10
      Then 操作成功

    Example: 使用預設分頁參數驗證成功
      When 系統驗證搜尋區塊目錄輸入參數，term "gallery"
      Then 操作成功
