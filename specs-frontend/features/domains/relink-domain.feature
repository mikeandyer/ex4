@ignore
Feature: 轉移網域

  用戶在已綁定的網域詳情頁將網域轉移至另一個網站。
  轉移為非同步操作，進度透過 SSE 即時更新。

  Background:
    Given 用戶 "Alice" 已登入
    And API 回傳以下網域詳情：
      | id         | domain      | status | website_id | website_name |
      | dom_abc123 | example.com | LINKED | ws_abc123  | 我的部落格   |
    And API 回傳以下網站：
      | id        | name     | status |
      | ws_def456 | 購物商城 | ACTIVE |
    And 用戶在「網域詳情」頁面

  # ========== 前置條件 ==========

  Rule: 前置（輸入驗證）- 目標網站 必須選取

    Example: 未選取目標網站時應顯示錯誤
      When 用戶點擊「轉移至其他網站」
      And 用戶提交表單
      Then 應顯示錯誤 "請選擇目標網站"

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 轉移進行中 應顯示即時進度

    Example: 轉移操作開始後顯示進度條
      When 用戶點擊「轉移至其他網站」
      And 用戶選擇「購物商城」
      And 用戶提交表單
      Then 「綁定進度」應可見

  Rule: 後置（視覺回饋）- 轉移完成時 應顯示提示「網域轉移成功」

    Example: 轉移操作完成後顯示成功提示
      Given API 回傳以下轉移進度：
        | domain_id  | operation | current_step | progress_percentage | status    |
        | dom_abc123 | relink    | completed    | 100                 | completed |
      When 用戶點擊「轉移至其他網站」
      And 用戶選擇「購物商城」
      And 用戶提交表單
      Then 應顯示提示 "網域轉移成功"

  Rule: 後置（視覺回饋）- 轉移失敗時 應顯示錯誤訊息

    Example: 轉移操作失敗時顯示錯誤
      Given API 回傳以下轉移進度：
        | domain_id  | operation | current_step   | progress_percentage | status | error                    |
        | dom_abc123 | relink    | updating_proxy | 50                  | failed | Proxy configuration failed |
      When 用戶點擊「轉移至其他網站」
      And 用戶選擇「購物商城」
      And 用戶提交表單
      Then 應顯示錯誤 "Proxy configuration failed"

  Rule: 後置（導航/狀態）- 轉移完成後 應顯示新綁定的網站

    Example: 轉移完成後詳情更新為新綁定的網站
      Given API 回傳以下轉移進度：
        | domain_id  | operation | current_step | progress_percentage | status    |
        | dom_abc123 | relink    | completed    | 100                 | completed |
      When 用戶點擊「轉移至其他網站」
      And 用戶選擇「購物商城」
      And 用戶提交表單
      Then 頁面應顯示 "購物商城"
