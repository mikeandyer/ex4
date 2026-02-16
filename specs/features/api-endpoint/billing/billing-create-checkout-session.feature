Feature: 建立結帳會話
  作為用戶
  我想要建立 Stripe 結帳會話
  以便支付網站託管訂閱費用

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證

    Example: 未認證用戶無法建立結帳會話
      When 未認證用戶以 price_id "price_site_hosting_monthly" 建立結帳會話
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <missing_param> 時失敗
      When 用戶 "Alice" 以下列資料建立結帳會話：
        | price_id   |
        | <price_id> |
      Then 操作失敗

      Examples:
        | missing_param | price_id |
        | price_id      |          |

  Rule: 前置（參數）- Price ID 必須為有效的 Stripe 價格

    Example: 無效的 price ID 無法建立結帳會話
      When 用戶 "Alice" 以 price_id "invalid_price_id" 建立結帳會話
      Then 操作失敗
      And 錯誤訊息應為 "invalid price_id"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 若 Stripe 客戶不存在應自動建立

    Example: 首次使用的用戶會自動建立 Stripe 客戶
      Given 用戶 "Alice" 無 Stripe 客戶記錄
      When 用戶 "Alice" 以 price_id "price_site_hosting_monthly" 建立結帳會話
      Then 操作成功
      And 用戶 "Alice" 應有 stripe_customer_id

  Rule: 後置（回應）- 應回傳結帳會話網址

    Example: 用戶建立網站託管結帳會話
      When 用戶 "Alice" 以 price_id "price_site_hosting_monthly" 建立結帳會話
      Then 操作成功
      And 回應應包含 checkout_url
