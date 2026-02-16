@ignore
Feature: 綁定網域

  用戶在已驗證的網域詳情頁選擇一個啟用中的網站，將網域綁定至該網站。
  綁定為非同步操作，進度透過 SSE 即時更新。

  Background:
    Given 用戶 "Alice" 已登入
    And API 回傳以下網域詳情：
      | id         | domain      | status   |
      | dom_abc123 | example.com | VERIFIED |
    And API 回傳以下網站：
      | id        | name       | status |
      | ws_abc123 | 我的部落格 | ACTIVE |
      | ws_def456 | 購物商城   | ACTIVE |
    And 用戶在「網域詳情」頁面

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 綁定進行中 應顯示即時進度

    Example: 綁定操作開始後顯示進度條
      When 用戶選擇「我的部落格」
      And 用戶點擊「綁定」
      Then 「綁定進度」應可見

  Rule: 後置（視覺回饋）- 綁定完成時 應顯示提示「網域綁定成功」

    Example: 綁定操作完成後顯示成功提示
      Given API 回傳以下綁定進度：
        | domain_id  | operation | current_step | progress_percentage | status    |
        | dom_abc123 | link      | completed    | 100                 | completed |
      When 用戶選擇「我的部落格」
      And 用戶點擊「綁定」
      Then 應顯示提示 "網域綁定成功"

  Rule: 後置（視覺回饋）- 綁定失敗時 應顯示錯誤訊息

    Example: 綁定操作失敗時顯示錯誤
      Given API 回傳以下綁定進度：
        | domain_id  | operation | current_step   | progress_percentage | status | error                    |
        | dom_abc123 | link      | updating_proxy | 60                  | failed | Proxy configuration failed |
      When 用戶選擇「我的部落格」
      And 用戶點擊「綁定」
      Then 應顯示錯誤 "Proxy configuration failed"

  Rule: 後置（導航/狀態）- 綁定完成後 狀態應更新為 LINKED

    Example: 綁定完成後顯示綁定的網站資訊
      Given API 回傳以下綁定進度：
        | domain_id  | operation | current_step | progress_percentage | status    |
        | dom_abc123 | link      | completed    | 100                 | completed |
      When 用戶選擇「我的部落格」
      And 用戶點擊「綁定」
      Then 頁面應顯示 "已綁定"
      And 頁面應顯示 "我的部落格"
