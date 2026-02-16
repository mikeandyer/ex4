@ignore
Feature: 管理帳務
  已登入用戶在帳務總覽頁面查看訂閱狀態、帳單紀錄、付款方式，
  並可開啟 Stripe Billing Portal 管理訂閱。

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「帳務總覽」頁面

  # ── BillingDashboardPage Rules ──

  Rule: 後置（視覺回饋） - 訂閱狀態卡片 應 顯示目前訂閱資訊

    Example: 有啟用中訂閱時顯示訂閱狀態
      Given API 回傳以下訂閱資訊：
        | subscription_id   | status | price_id              | current_period_end     | cancel_at_period_end |
        | sub_hosting_001   | ACTIVE | price_starter_monthly | 2026-03-15T00:00:00Z   | false                |
      Then 「訂閱狀態卡片」應可見
      And 頁面應顯示 "啟用中"

    Example: 無訂閱時顯示尚無訂閱提示
      Given API 回傳以下訂閱資訊：
        | subscription_id | status | price_id | current_period_end | cancel_at_period_end |
      Then 應顯示提示 "尚無訂閱"

  Rule: 後置（視覺回饋） - 帳單列表 應 顯示歷史帳單紀錄

    Example: 有帳單紀錄時顯示帳單列表
      Given API 回傳以下帳單紀錄：
        | invoice_id | amount | currency | status | created_at               | pdf_url                                          |
        | inv_001    | 900    | usd      | paid   | 2026-01-15T00:00:00Z     | https://pay.stripe.com/invoice/acct_1/inv_001/pdf |
        | inv_002    | 900    | usd      | paid   | 2026-02-15T00:00:00Z     | https://pay.stripe.com/invoice/acct_1/inv_002/pdf |
      Then 頁面應顯示以下帳單紀錄：
        | invoice_id | amount | currency | status | created_at               | pdf_url                                          |
        | inv_001    | 900    | usd      | paid   | 2026-01-15T00:00:00Z     | https://pay.stripe.com/invoice/acct_1/inv_001/pdf |
        | inv_002    | 900    | usd      | paid   | 2026-02-15T00:00:00Z     | https://pay.stripe.com/invoice/acct_1/inv_002/pdf |

    Example: 無帳單紀錄時顯示空狀態
      Given API 回傳以下帳單紀錄：
        | invoice_id | amount | currency | status | created_at | pdf_url |
      Then 應顯示空狀態提示

  Rule: 後置（視覺回饋） - 付款方式卡片 應 顯示已儲存的付款方式

    Example: 有付款方式時顯示卡片資訊
      Given API 回傳以下付款方式：
        | id       | brand | last4 | exp_month | exp_year | is_default |
        | pm_visa1 | visa  | 4242  | 12        | 2027     | true       |
      Then 頁面應顯示以下付款方式：
        | brand | last4 | exp_month | exp_year | is_default |
        | visa  | 4242  | 12        | 2027     | true       |

    Example: 無付款方式時顯示空狀態
      Given API 回傳以下付款方式：
        | id | brand | last4 | exp_month | exp_year | is_default |
      Then 應顯示空狀態提示

  # ── OpenBillingPortal Rules ──

  Rule: 後置（視覺回饋） - 管理訂閱按鈕 應 在建立帳務管理工作階段時顯示載入狀態

    Example: 點擊管理訂閱後按鈕顯示載入狀態
      Given API 回傳以下訂閱資訊：
        | subscription_id   | status | price_id              | current_period_end     | cancel_at_period_end |
        | sub_hosting_001   | ACTIVE | price_starter_monthly | 2026-03-15T00:00:00Z   | false                |
      When 用戶點擊「管理訂閱」
      Then 應顯示載入狀態

  Rule: 後置（導航/狀態） - 用戶 應 在帳務管理工作階段建立成功時被導向外部帳務管理頁面

    Example: 成功建立帳務管理工作階段後導向 Stripe Billing Portal
      Given API 回傳以下訂閱資訊：
        | subscription_id   | status | price_id              | current_period_end     | cancel_at_period_end |
        | sub_hosting_001   | ACTIVE | price_starter_monthly | 2026-03-15T00:00:00Z   | false                |
      And API 回傳以下帳務管理工作階段：
        | portal_url                                              |
        | https://billing.stripe.com/p/session/test_abc123        |
      When 用戶點擊「管理訂閱」
      Then 用戶應被導向外部帳務管理頁面 "https://billing.stripe.com/p/session/test_abc123"

  Rule: 後置（視覺回饋） - 頁面 應 在無帳務帳號時顯示錯誤訊息

    Example: 無 Stripe 客戶記錄時顯示錯誤
      Given API 回傳以下訂閱資訊：
        | subscription_id   | status | price_id              | current_period_end     | cancel_at_period_end |
        | sub_hosting_001   | ACTIVE | price_starter_monthly | 2026-03-15T00:00:00Z   | false                |
      And API 回傳錯誤 403
      When 用戶點擊「管理訂閱」
      Then 應顯示錯誤 "找不到帳務帳號"
