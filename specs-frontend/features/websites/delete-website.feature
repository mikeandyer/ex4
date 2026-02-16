@ignore
Feature: 刪除網站

  用戶在網站詳情頁面永久刪除一個網站及其所有資源。

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「網站詳情」頁面
    And API 回傳以下網站詳情：
      | id        | name       | status |
      | ws_abc123 | 我的部落格 | ACTIVE |

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 成功刪除時 應顯示提示「網站已刪除」

    Example: 刪除網站成功時顯示提示
      When 用戶點擊「刪除」
      Then 應顯示提示 "網站已刪除"

  Rule: 後置（視覺回饋）- 找不到網站時 應顯示錯誤

    Example: 網站不存在時顯示錯誤
      Given API 「DELETE /websites/{website_id}」回傳錯誤 404，訊息為 "NOT_FOUND"
      When 用戶點擊「刪除」
      Then 應顯示錯誤 "找不到該網站"

  Rule: 後置（導航/狀態）- 刪除成功後 應導向網站列表頁

    Example: 刪除成功後導向列表頁
      When 用戶點擊「刪除」
      Then 用戶應被導向「網站列表」頁面
