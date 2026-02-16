@ignore
Feature: 刪除網域

  用戶在網域詳情頁永久刪除一筆網域記錄。網域必須已解綁才能刪除。

  Background:
    Given 用戶 "Alice" 已登入
    And API 回傳以下網域詳情：
      | id         | domain      | status   |
      | dom_abc123 | example.com | VERIFIED |
    And 用戶在「網域詳情」頁面

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 成功刪除時 應顯示提示「網域已刪除」

    Example: 刪除網域成功時顯示提示
      When 用戶點擊「刪除」
      Then 應顯示提示 "網域已刪除"

  Rule: 後置（視覺回饋）- 仍在綁定中(403)時 應顯示錯誤

    Example: 網域仍在綁定中時顯示錯誤
      Given API 「DELETE /domains/{domain_id}」回傳錯誤 403，訊息為 "DOMAIN_STILL_LINKED"
      When 用戶點擊「刪除」
      Then 應顯示錯誤 "請先解綁網域再刪除"

  Rule: 後置（導航/狀態）- 刪除成功後 應導向網域列表頁

    Example: 刪除成功後導向列表頁
      When 用戶點擊「刪除」
      Then 用戶應被導向「網域列表」頁面
