Feature: 取得付款方式
  作為用戶
  我想要查看已儲存的付款方式
  以便了解哪些信用卡已建檔

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證

    Example: 未認證用戶無法查詢付款方式
      When 未認證用戶查詢付款方式
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須有 Stripe 客戶記錄

    Example: 無帳務帳戶的用戶看到空列表
      Given 用戶 "Alice" 無 Stripe 客戶記錄
      When 用戶 "Alice" 查詢付款方式
      Then 操作成功
      And 查詢結果應為空

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳已儲存的付款方式

    Example: 有儲存信用卡的用戶看到列表
      Given 用戶 "Alice" 的 stripe_customer_id 為 "cus_alice123"
      And Stripe 有以下客戶 "cus_alice123" 的付款方式：
        | id       | brand      | last4 | exp_month | exp_year | is_default |
        | pm_visa1 | visa       | 4242  | 12        | 2025     | true       |
        | pm_mc1   | mastercard | 5555  | 06        | 2026     | false      |
      When 用戶 "Alice" 查詢付款方式
      Then 操作成功
      And 查詢結果應包含：
        | brand      | last4 | exp_month | exp_year | is_default |
        | visa       | 4242  | 12        | 2025     | true       |
        | mastercard | 5555  | 06        | 2026     | false      |

  Rule: 後置（回應）- 無付款方式時回傳空列表

    Example: 無儲存信用卡的用戶
      Given 用戶 "Alice" 的 stripe_customer_id 為 "cus_alice123"
      And Stripe 無客戶 "cus_alice123" 的付款方式
      When 用戶 "Alice" 查詢付款方式
      Then 操作成功
      And 查詢結果應為空
