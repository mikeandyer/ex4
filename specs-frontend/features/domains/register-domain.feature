@ignore
Feature: 註冊網域

  用戶在「註冊網域」頁面輸入自訂網域名稱並提交，系統註冊網域並顯示 DNS 設定指引。

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「註冊網域」頁面

  # ========== 前置條件 ==========

  Rule: 前置（輸入驗證）- 網域 必須提供

    Example: 未輸入網域時應顯示錯誤
      When 用戶提交表單
      Then 應顯示錯誤 "網域為必填"

  Rule: 前置（輸入驗證）- 網域格式 必須有效

    Example: 無效網域格式時應顯示錯誤
      When 用戶在「網域」輸入 "not-a-domain"
      And 用戶提交表單
      Then 應顯示錯誤 "無效的網域格式"

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 成功時 應顯示 DNS 設定指引

    Example: 註冊成功後顯示 A 記錄與 CNAME 記錄設定
      Given API 回傳以下註冊結果：
        | id         | domain      | status      |
        | dom_abc123 | example.com | PENDING_DNS |
      And API 回傳以下 DNS 設定指引：
        | a_record_host | a_record_value | cname_host | cname_value        |
        | example.com   | 203.0.113.50   | www        | pointing.clouba.net |
      When 用戶在「網域」輸入 "example.com"
      And 用戶提交表單
      Then 頁面應顯示 "203.0.113.50"
      And 頁面應顯示 "pointing.clouba.net"

  Rule: 後置（視覺回饋）- 格式無效(400)時 應顯示欄位錯誤

    Example: API 回傳格式無效時顯示錯誤
      Given API 「POST /domains」回傳錯誤 400，訊息為 "INVALID_DOMAIN_FORMAT"
      When 用戶在「網域」輸入 "bad..domain"
      And 用戶提交表單
      Then 應顯示錯誤 "無效的網域格式"

  Rule: 後置（視覺回饋）- 已註冊(409)時 應顯示錯誤

    Example: 網域已被註冊時顯示錯誤
      Given API 「POST /domains」回傳錯誤 409，訊息為 "DOMAIN_ALREADY_REGISTERED"
      When 用戶在「網域」輸入 "taken.com"
      And 用戶提交表單
      Then 應顯示錯誤 "該網域已被註冊"

  Rule: 後置（導航/狀態）- 成功時 應導向網域詳情頁

    Example: 註冊成功後導向網域詳情頁
      Given API 回傳以下註冊結果：
        | id         | domain      | status      |
        | dom_abc123 | example.com | PENDING_DNS |
      When 用戶在「網域」輸入 "example.com"
      And 用戶提交表單
      Then 用戶應被導向「網域詳情」頁面
      And URL 應為 "/domains/dom_abc123"
