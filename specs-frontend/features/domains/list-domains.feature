@ignore
Feature: 瀏覽網域列表

  用戶在「網域列表」頁面瀏覽所有已註冊的自訂網域，並查看配額使用狀況。

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「網域列表」頁面

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 有網域時 應顯示網域卡片列表與配額

    Example: 顯示網域列表與配額摘要
      Given API 回傳以下網域配額：
        | total | used | remaining |
        | 4     | 2    | 2         |
      And API 回傳以下網域列表：
        | id         | domain      | status      | website_name |
        | dom_abc123 | example.com | LINKED      | 我的部落格   |
        | dom_def456 | myshop.com  | PENDING_DNS |              |
      Then 頁面應顯示 "已使用 2 / 4 個網域"
      And 頁面應顯示以下網域列表：
        | domain      | status      | website_name |
        | example.com | 已綁定      | 我的部落格   |
        | myshop.com  | 等待 DNS 設定 |            |

  Rule: 後置（視覺回饋）- 無網域時 應顯示空狀態提示

    Example: 沒有網域時顯示空狀態
      Given API 回傳以下網域配額：
        | total | used | remaining |
        | 4     | 0    | 4         |
      And API 回傳以下網域列表：
        | id | domain | status | website_name |
      Then 應顯示空狀態提示

  Rule: 後置（視覺回饋）- 配額已滿時 應停用新增按鈕

    Example: 配額已滿時無法新增網域
      Given API 回傳以下網域配額：
        | total | used | remaining |
        | 2     | 2    | 0         |
      And API 回傳以下網域列表：
        | id         | domain      | status   | website_name |
        | dom_abc123 | example.com | VERIFIED |              |
        | dom_def456 | myshop.com  | LINKED   | 我的部落格   |
      Then 頁面應顯示 "網域數量已達上限"
      And 「新增網域」應為 "停用"
