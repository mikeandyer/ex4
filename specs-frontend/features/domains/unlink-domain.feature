@ignore
Feature: 解綁網域

  用戶在已綁定的網域詳情頁將網域從網站解綁。
  解綁為非同步操作，進度透過 SSE 即時更新。

  Background:
    Given 用戶 "Alice" 已登入
    And API 回傳以下網域詳情：
      | id         | domain      | status | website_id | website_name |
      | dom_abc123 | example.com | LINKED | ws_abc123  | 我的部落格   |
    And 用戶在「網域詳情」頁面

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 解綁進行中 應顯示即時進度

    Example: 解綁操作開始後顯示進度條
      When 用戶點擊「解綁」
      Then 「綁定進度」應可見

  Rule: 後置（視覺回饋）- 解綁完成時 應顯示提示「網域已解綁」

    Example: 解綁操作完成後顯示成功提示
      Given API 回傳以下解綁進度：
        | domain_id  | operation | current_step | progress_percentage | status    |
        | dom_abc123 | unlink    | completed    | 100                 | completed |
      When 用戶點擊「解綁」
      Then 應顯示提示 "網域已解綁"

  Rule: 後置（視覺回饋）- 解綁失敗時 應顯示錯誤訊息

    Example: 解綁操作失敗時顯示錯誤
      Given API 回傳以下解綁進度：
        | domain_id  | operation | current_step     | progress_percentage | status | error                |
        | dom_abc123 | unlink    | removing_proxy   | 40                  | failed | Proxy removal failed |
      When 用戶點擊「解綁」
      Then 應顯示錯誤 "Proxy removal failed"

  Rule: 後置（導航/狀態）- 解綁完成後 狀態應恢復為 VERIFIED

    Example: 解綁完成後狀態更新
      Given API 回傳以下解綁進度：
        | domain_id  | operation | current_step | progress_percentage | status    |
        | dom_abc123 | unlink    | completed    | 100                 | completed |
      When 用戶點擊「解綁」
      Then 頁面應顯示 "已驗證"
