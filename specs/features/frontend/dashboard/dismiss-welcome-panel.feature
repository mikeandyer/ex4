Feature: 關閉歡迎面板

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「Dashboard」頁面

  # ========== 前置條件 ==========

  Rule: 前置（頁面狀態）- 「Welcome Panel」必須顯示

    Example: 首次進入 Dashboard 時 Welcome Panel 可見
      Given 「Welcome Panel」顯示為 "可見"
      Then 「Welcome Panel」應可見

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 點擊關閉後「Welcome Panel」應立即消失

    Example: 點擊「×」後 Welcome Panel 從頁面消失
      Given 「Welcome Panel」顯示為 "可見"
      When 用戶點擊「關閉歡迎面板」
      Then 「Welcome Panel」應不可見

  Rule: 後置（導航/狀態）- 關閉後重新進入 Dashboard 不再顯示「Welcome Panel」

    Example: 關閉 Welcome Panel 後重新載入 Dashboard 不再顯示
      Given 「Welcome Panel」顯示為 "可見"
      When 用戶點擊「關閉歡迎面板」
      And 用戶前往「Dashboard」頁面
      Then 「Welcome Panel」應不可見
