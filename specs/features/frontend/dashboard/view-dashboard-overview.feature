Feature: 瀏覽 Dashboard 總覽

  Background:
    Given 用戶 "Alice" 已登入

  # ========== 前置條件 ==========

  Rule: 前置（頁面狀態）- Dashboard 各核心小工具必須顯示

    Example: 進入 Dashboard 後四個核心小工具可見
      Given 用戶在「Dashboard」頁面
      Then 「At a Glance 小工具」應可見
      And 「Quick Draft 小工具」應可見
      And 「近期留言小工具」應可見

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- Dashboard 載入時應顯示各小工具的載入狀態

    Example: 剛進入 Dashboard 時各小工具顯示載入狀態
      When 用戶前往「Dashboard」頁面
      Then 應顯示載入狀態

  Rule: 後置（視覺回饋）- 「At a Glance」應顯示文章、頁面、留言總數

    Example: At a Glance 小工具顯示正確的統計數字
      Given API 回傳以下文章：
        | total |
        | 42    |
      And API 回傳以下頁面：
        | total |
        | 5     |
      And API 回傳以下留言：
        | total |
        | 13    |
      And 用戶在「Dashboard」頁面
      Then 頁面應顯示 "42 篇文章"
      And 頁面應顯示 "5 個頁面"
      And 頁面應顯示 "13 則留言"

  Rule: 後置（導航/狀態）- 點擊文章統計連結應導向文章列表頁

    Example: 點擊「At a Glance」文章數連結後導向文章列表頁
      Given 用戶在「Dashboard」頁面
      When 用戶點擊「文章統計」
      Then 用戶應被導向「文章列表」頁面

  Rule: 後置（導航/狀態）- 點擊頁面統計連結應導向頁面列表頁

    Example: 點擊「At a Glance」頁面數連結後導向頁面列表頁
      Given 用戶在「Dashboard」頁面
      When 用戶點擊「頁面統計」
      Then 用戶應被導向「頁面列表」頁面

  Rule: 後置（導航/狀態）- 點擊留言統計連結應導向留言列表頁

    Example: 點擊「At a Glance」留言數連結後導向留言列表頁
      Given 用戶在「Dashboard」頁面
      When 用戶點擊「留言統計」
      Then 用戶應被導向「留言列表」頁面
