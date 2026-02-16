@ignore
Feature: 開始結帳
  已登入用戶在定價頁面選擇方案後，建立 Stripe Checkout Session 並導向結帳頁面。

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「方案定價」頁面
    And API 回傳以下定價方案：
      | price_id                   | product_name   | amount | currency | interval |
      | price_starter_monthly      | Starter        | 900    | usd      | month    |
      | price_pro_monthly          | Pro            | 2500   | usd      | month    |

  Rule: 後置（視覺回饋） - 結帳按鈕 應 在建立結帳工作階段時顯示載入狀態

    Example: 點擊訂閱後按鈕顯示載入狀態
      When 用戶點擊「訂閱 Starter」
      Then 應顯示載入狀態

  Rule: 後置（導航/狀態） - 用戶 應 在結帳工作階段建立成功時被導向外部結帳頁面

    Example: 成功建立結帳工作階段後導向 Stripe Checkout
      Given API 回傳以下結帳工作階段：
        | checkout_url                                        |
        | https://checkout.stripe.com/c/pay/cs_test_abc123    |
      When 用戶點擊「訂閱 Starter」
      Then 用戶應被導向外部結帳頁面 "https://checkout.stripe.com/c/pay/cs_test_abc123"

  Rule: 後置（視覺回饋） - 頁面 應 在結帳請求失敗時顯示錯誤訊息

    Example: price_id 無效時顯示錯誤
      Given API 回傳錯誤 400
      When 用戶點擊「訂閱 Starter」
      Then 應顯示錯誤 "無效的定價方案"
