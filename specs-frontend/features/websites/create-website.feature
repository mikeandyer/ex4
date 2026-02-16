@ignore
Feature: 建立網站

  用戶在「建立網站」頁面填入網站資訊並提交表單，系統建立新的 WordPress 網站。

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「建立網站」頁面
    And API 回傳以下產業選項：
      | value                  |
      | Food & Beverage        |
      | Technology             |
      | Healthcare             |
      | Education              |
      | Retail                 |
      | Professional Services  |

  # ------------------------------------------------------------------
  # 前置（輸入驗證）
  # ------------------------------------------------------------------

  Rule: 前置（輸入驗證）- 必要欄位 必須提供

    Scenario Outline: 缺少必要欄位時顯示錯誤
      When 用戶填入以下資料：
        | name   | industry   |
        | <name> | <industry> |
      And 用戶提交表單
      Then 「<field>」應顯示錯誤 "<message>"

      Examples:
        | name       | industry        | field      | message      |
        |            | Technology      | 名稱       | 名稱為必填   |
        | 我的網站   |                 | 產業       | 產業為必填   |

  Rule: 前置（輸入驗證）- 名稱 不可超過 100 字元

    Example: 名稱超過 100 字元時顯示錯誤
      When 用戶在「名稱」輸入 "AAAAAAAAAABBBBBBBBBBCCCCCCCCCCDDDDDDDDDDEEEEEEEEEEFFFFFFFFF GGGGGGGGGGHHHHHHHHHHIIIIIIIIIIJJJJJJJJJJK"
      And 用戶選擇「Technology」
      And 用戶提交表單
      Then 「名稱」應顯示錯誤 "名稱不可超過 100 字元"

  # ------------------------------------------------------------------
  # 後置（視覺回饋）— 建立結果
  # ------------------------------------------------------------------

  Rule: 後置（視覺回饋）- 成功時 應顯示提示「網站建立成功」

    Example: 建立網站成功時顯示成功提示
      Given API 回傳以下網站：
        | id         | name     | subdomain        | status       |
        | ws_abc123  | 我的部落格 | my-blog-abc123 | PROVISIONING |
      When 用戶填入以下資料：
        | name       | industry    |
        | 我的部落格 | Technology  |
      And 用戶提交表單
      Then 應顯示提示 "網站建立成功"

  Rule: 後置（視覺回饋）- 驗證失敗(400)時 應顯示欄位層級錯誤

    Example: API 回傳 400 時顯示欄位層級錯誤
      Given API 「POST /websites」回傳錯誤 400，訊息為 "name must not exceed 100 characters"
      When 用戶填入以下資料：
        | name       | industry    |
        | 我的部落格 | Technology  |
      And 用戶提交表單
      Then 「名稱」應顯示錯誤 "name must not exceed 100 characters"

  Rule: 後置（視覺回饋）- 免費方案上限(403)時 應顯示錯誤「免費方案網站數量已達上限」

    Example: API 回傳 403 時顯示免費方案上限錯誤
      Given API 「POST /websites」回傳錯誤 403，訊息為 "free plan allows only 1 website"
      When 用戶填入以下資料：
        | name       | industry    |
        | 第二個網站 | Education   |
      And 用戶提交表單
      Then 應顯示錯誤 "免費方案網站數量已達上限"

  # ------------------------------------------------------------------
  # 後置（導航/狀態）
  # ------------------------------------------------------------------

  Rule: 後置（導航/狀態）- 成功時 應導向網站詳情頁

    Example: 建立網站成功後導向該網站詳情頁
      Given API 回傳以下網站：
        | id         | name     | subdomain        | status       |
        | ws_abc123  | 我的部落格 | my-blog-abc123 | PROVISIONING |
      When 用戶填入以下資料：
        | name       | industry    |
        | 我的部落格 | Technology  |
      And 用戶提交表單
      Then 用戶應被導向「網站詳情」頁面
      And URL 應為 "/websites/ws_abc123"

  # ------------------------------------------------------------------
  # 後置（視覺回饋）— CreateWebsitePage 頁面狀態
  # ------------------------------------------------------------------

  Rule: 後置（視覺回饋）- can_create 為 true 且 requires_payment 為 true 時 應顯示付費提示

    Example: 需要付費時顯示付費提示
      Given API 回傳以下建立資格：
        | can_create | requires_payment | trial_sites_remaining | price_per_month |
        | true       | true             | 0                     | 1500            |
      Then 頁面應顯示 "此網站需要付費方案"

  Rule: 後置（視覺回饋）- 檢查建立資格中 應顯示載入狀態

    Example: 檢查建立資格時顯示載入狀態
      Then 應顯示載入狀態
