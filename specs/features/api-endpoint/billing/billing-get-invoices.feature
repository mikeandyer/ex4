Feature: 取得發票記錄
  作為用戶
  我想要查看我的發票記錄
  以便追蹤付款並下載收據

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證

    Example: 未認證用戶無法查詢發票
      When 未認證用戶查詢發票記錄
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須有 Stripe 客戶記錄

    Example: 無帳務帳戶的用戶看到空結果
      Given 用戶 "Alice" 無 Stripe 客戶記錄
      When 用戶 "Alice" 查詢發票記錄
      Then 操作成功
      And 查詢結果應為空

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應以時間倒序回傳發票列表

    Example: 有發票的用戶查看付款紀錄
      Given 用戶 "Alice" 的 stripe_customer_id 為 "cus_alice123"
      And Stripe 有以下客戶 "cus_alice123" 的發票：
        | invoice_id | amount | currency | status | created_at           |
        | inv_002    | 1500   | usd      | paid   | 2024-02-15T00:00:00Z |
        | inv_001    | 1500   | usd      | paid   | 2024-01-15T00:00:00Z |
      When 用戶 "Alice" 查詢發票記錄
      Then 操作成功
      And 查詢結果應包含：
        | invoice_id | amount | currency | status | created_at           |
        | inv_002    | 1500   | usd      | paid   | 2024-02-15T00:00:00Z |
        | inv_001    | 1500   | usd      | paid   | 2024-01-15T00:00:00Z |

  Rule: 後置（回應）- 發票列表應支援 limit 參數

    Example: 用戶以 limit 查詢發票
      Given 用戶 "Alice" 的 stripe_customer_id 為 "cus_alice123"
      And Stripe 有 20 筆客戶 "cus_alice123" 的發票
      When 用戶 "Alice" 查詢發票記錄，limit 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆發票
