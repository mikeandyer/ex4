@ignore
Feature: 瀏覽網站列表

  用戶在「網站列表」頁面瀏覽所有擁有的網站，以 WebsiteCard 呈現名稱與狀態。

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「網站列表」頁面

  # ------------------------------------------------------------------
  # 後置（視覺回饋）
  # ------------------------------------------------------------------

  Rule: 後置（視覺回饋）- 有網站時 應顯示 WebsiteCard 列表

    Example: 用戶擁有多個網站時顯示網站卡片列表
      Given API 回傳以下網站列表：
        | id         | name       | status       |
        | ws_abc123  | 我的部落格 | ACTIVE       |
        | ws_def456  | 購物商城   | DEPLOYING    |
        | ws_ghi789  | 公司官網   | FAILED       |
      Then 頁面應顯示以下網站列表：
        | name       | status   |
        | 我的部落格 | 已啟用   |
        | 購物商城   | 部署中   |
        | 公司官網   | 失敗     |

  Rule: 後置（視覺回饋）- 無網站時 應顯示空狀態提示

    Example: 用戶沒有任何網站時顯示空狀態
      Given API 回傳以下網站列表：
        | id | name | status |
      Then 應顯示空狀態提示
