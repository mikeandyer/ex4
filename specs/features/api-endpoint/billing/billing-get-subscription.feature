Feature: 取得訂閱資訊
  作為用戶
  我想要查看目前的訂閱狀態
  以便了解方案詳情和帳務週期

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證

    Example: 未認證用戶無法查詢訂閱
      When 未認證用戶查詢訂閱資訊
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳有效訂閱詳情

    Example: 有訂閱的用戶查看詳情
      Given 用戶 "Alice" 有有效訂閱：
        | stripe_subscription_id | status | price_id                   | website_id | current_period_start | current_period_end   | cancel_at_period_end |
        | sub_hosting_001        | ACTIVE | price_site_hosting_monthly | ws_blog123 | 2024-01-15T00:00:00Z | 2024-02-15T00:00:00Z | false                |
      When 用戶 "Alice" 查詢訂閱資訊
      Then 操作成功
      And 查詢結果應包含：
        | subscription_id | status | price_id                   | website_id | cancel_at_period_end |
        | sub_hosting_001 | ACTIVE | price_site_hosting_monthly | ws_blog123 | false                |

  Rule: 後置（回應）- 無訂閱時應回傳 null

    Example: 無訂閱的用戶
      Given 用戶 "Alice" 無有效訂閱
      When 用戶 "Alice" 查詢訂閱資訊
      Then 操作成功
      And 查詢結果應為 null
