Feature: 建立帳務管理入口會話
  作為用戶
  我想要開啟 Stripe 帳務管理入口
  以便管理我的訂閱、更新付款方式並查看發票

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證

    Example: 未認證用戶無法建立帳務管理入口會話
      When 未認證用戶建立帳務管理入口會話
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須有 Stripe 客戶記錄

    Example: 無 Stripe 客戶記錄的用戶無法開啟帳務管理入口
      Given 用戶 "Alice" 無 Stripe 客戶記錄
      When 用戶 "Alice" 建立帳務管理入口會話
      Then 操作失敗
      And 錯誤訊息應為 "no billing account found"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳帳務管理入口網址

    Example: 有訂閱的用戶開啟帳務管理入口
      Given 用戶 "Alice" 的 stripe_customer_id 為 "cus_alice123"
      When 用戶 "Alice" 建立帳務管理入口會話
      Then 操作成功
      And 回應應包含 portal_url
