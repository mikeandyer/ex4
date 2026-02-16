Feature: 取得定價方案
  作為用戶
  我想要查看可用的定價方案
  以便決定要訂閱哪個方案

  # ========== 前置條件 ==========

  # 無前置條件 - 這是公開端點

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳所有有效定價方案

    Example: 用戶查看可用方案
      Given Stripe 有以下有效價格：
        | price_id                   | product_name | amount | currency | interval |
        | price_site_hosting_monthly | Site Hosting | 1500   | usd      | month    |
      When 用戶查詢定價方案
      Then 操作成功
      And 查詢結果應包含：
        | price_id                   | product_name | amount | currency | interval |
        | price_site_hosting_monthly | Site Hosting | 1500   | usd      | month    |

  Rule: 後置（回應）- 無方案時應回傳空列表

    Example: 無有效方案設定
      Given Stripe 無有效價格
      When 用戶查詢定價方案
      Then 操作成功
      And 查詢結果應為空
