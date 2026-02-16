@ignore
Feature: 檢視網站詳情

  用戶檢視特定網站的詳細資訊，依據網站狀態顯示不同內容。

  Background:
    Given 用戶 "Alice" 已登入

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- PROVISIONING 狀態 應顯示部署進度

    Example: 配置中的網站顯示進度條與目前步驟
      Given API 回傳以下網站詳情：
        | id        | name       | status       | current_step         | progress_percentage |
        | ws_abc123 | 我的部落格 | PROVISIONING | Allocating resources | 20                  |
      When 用戶前往「網站詳情」頁面
      Then 「部署進度」應可見
      And 頁面應顯示 "Allocating resources"
      And 頁面應顯示 "20%"

  Rule: 後置（視覺回饋）- DEPLOYING 狀態 應顯示部署進度與百分比

    Example: 部署中的網站顯示進度條與百分比
      Given API 回傳以下網站詳情：
        | id        | name       | status    | current_step          | progress_percentage |
        | ws_abc123 | 我的部落格 | DEPLOYING | Installing WordPress  | 75                  |
      When 用戶前往「網站詳情」頁面
      Then 「部署進度」應可見
      And 頁面應顯示 "Installing WordPress"
      And 頁面應顯示 "75%"

  Rule: 後置（視覺回饋）- ACTIVE 狀態 應顯示 WordPress URL 與管理員帳密

    Example: 已啟用的網站顯示存取資訊
      Given API 回傳以下網站詳情：
        | id        | name       | status | wordpress_url                               | wp_admin_url                                       | wp_admin_user | linked_domain |
        | ws_abc123 | 我的部落格 | ACTIVE | https://my-blog-abc123.website-builder.com  | https://my-blog-abc123.website-builder.com/wp-admin | admin         | myblog.com    |
      When 用戶前往「網站詳情」頁面
      Then 頁面應顯示 "https://my-blog-abc123.website-builder.com"
      And 頁面應顯示 "admin"
      And 頁面應顯示 "myblog.com"

  Rule: 後置（視覺回饋）- FAILED 狀態 應顯示錯誤訊息

    Example: 失敗的網站顯示錯誤訊息與失敗步驟
      Given API 回傳以下網站詳情：
        | id        | name       | status | current_step         | error_message           |
        | ws_abc123 | 我的部落格 | FAILED | Installing WordPress | Resource limit exceeded |
      When 用戶前往「網站詳情」頁面
      Then 頁面應顯示 "Resource limit exceeded"
      And 頁面應顯示 "Installing WordPress"

  Rule: 後置（視覺回饋）- 找不到網站時 應顯示錯誤訊息

    Example: 網站不存在時顯示找不到訊息
      Given API 回傳錯誤 404
      When 用戶前往「網站詳情」頁面
      Then 頁面應顯示 "找不到該網站"
