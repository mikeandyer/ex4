Feature: 處理 Stripe Webhook
  作為 Stripe 付款系統
  我想要通知平台付款事件
  以便訂閱與網站狀態保持同步

  # ========== 前置條件 ==========

  Rule: 前置（參數）- Webhook 簽章必須有效

    Example: 無效簽章被拒絕
      When Stripe 發送簽章無效的 webhook
      Then 操作失敗
      And 錯誤訊息應為 "invalid webhook signature"

  Rule: 前置（參數）- 事件類型必須為支援的類型

    Example: 不支援的事件類型被忽略
      When Stripe 發送事件類型為 "charge.refunded" 的 webhook
      Then 操作成功
      And 不應有任何狀態變更

  # ========== 後置條件：checkout.session.completed ==========

  Rule: 後置（狀態）- 結帳完成時應建立訂閱

    Example: Stripe 通知網站託管結帳完成
      Given 用戶 "Alice" 的 stripe_customer_id 為 "cus_alice123"
      And Stripe 結帳會話 "cs_001" 包含 metadata：
        | field           | value                      |
        | user_id         | Alice 的用戶 id            |
        | website_id      | ws_blog123                 |
        | subscription_id | sub_hosting_001            |
        | price_id        | price_site_hosting_monthly |
      When Stripe 發送 "checkout.session.completed" 事件，會話為 "cs_001"
      Then 操作成功
      And 訂閱應存在且包含：
        | stripe_subscription_id | status | website_id |
        | sub_hosting_001        | ACTIVE | ws_blog123 |
      And 網站 "ws_blog123" 的 subscription_status 應為 "ACTIVE"

  Rule: 後置（狀態）- 結帳完成時應升級用戶方案

    Example: 首次訂閱後用戶方案升級為 PAID
      Given 用戶 "Alice" 的 stripe_customer_id 為 "cus_alice123"
      And 用戶 "Alice" 方案為 "FREE"
      And Stripe 結帳會話 "cs_002" 包含 metadata：
        | field           | value                      |
        | user_id         | Alice 的用戶 id            |
        | subscription_id | sub_hosting_002            |
        | price_id        | price_site_hosting_monthly |
      When Stripe 發送 "checkout.session.completed" 事件，會話為 "cs_002"
      Then 操作成功
      And 用戶 "Alice" 方案應為 "PAID"

  # ========== 後置條件：customer.subscription.updated ==========

  Rule: 後置（狀態）- 訂閱更新時應同步狀態

    Example: 訂閱狀態變更為逾期
      Given 訂閱存在且包含：
        | stripe_subscription_id | status | website_id |
        | sub_hosting_001        | ACTIVE | ws_blog123 |
      When Stripe 發送 "customer.subscription.updated" 事件，訂閱 "sub_hosting_001" 狀態為 "past_due"
      Then 操作成功
      And 訂閱 "sub_hosting_001" 狀態應為 "PAST_DUE"
      And 網站 "ws_blog123" 的 subscription_status 應為 "PAST_DUE"

  # ========== 後置條件：customer.subscription.deleted ==========

  Rule: 後置（狀態）- 訂閱刪除時應取消訂閱

    Example: Stripe 終止訂閱
      Given 訂閱存在且包含：
        | stripe_subscription_id | status | website_id |
        | sub_hosting_001        | ACTIVE | ws_blog123 |
      When Stripe 發送 "customer.subscription.deleted" 事件，訂閱為 "sub_hosting_001"
      Then 操作成功
      And 訂閱 "sub_hosting_001" 狀態應為 "CANCELED"
      And 網站 "ws_blog123" 的 subscription_status 應為 "CANCELED"

  Rule: 後置（狀態）- 無有效訂閱時應降級用戶方案

    Example: 無剩餘訂閱的用戶降級為 FREE
      Given 用戶 "Alice" 方案為 "PAID"
      And 用戶 "Alice" 僅有一個訂閱：
        | stripe_subscription_id | status | website_id |
        | sub_hosting_001        | ACTIVE | ws_blog123 |
      When Stripe 發送 "customer.subscription.deleted" 事件，訂閱為 "sub_hosting_001"
      Then 操作成功
      And 用戶 "Alice" 方案應為 "FREE"
