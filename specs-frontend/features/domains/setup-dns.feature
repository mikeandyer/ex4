@ignore
Feature: 設定 DNS

  用戶在網域詳情頁檢查 DNS 傳播狀態，並在傳播足夠後進行 DNS 驗證。

  Background:
    Given 用戶 "Alice" 已登入
    And API 回傳以下網域詳情：
      | id         | domain      | status      |
      | dom_abc123 | example.com | PENDING_DNS |
    And 用戶在「網域詳情」頁面

  # ========== 後置條件（檢查 DNS 傳播） ==========

  Rule: 後置（視覺回饋）- 檢查 DNS 後 應顯示傳播百分比

    Example: 顯示 A 記錄與 CNAME 傳播百分比
      Given API 回傳以下 DNS 傳播結果：
        | domain      | a_record_propagation | cname_propagation | ready_to_verify |
        | example.com | 80                   | 60                | true            |
      When 用戶點擊「檢查 DNS」
      Then 頁面應顯示 "80%"
      And 頁面應顯示 "60%"

  Rule: 後置（視覺回饋）- 傳播足夠時 應啟用驗證按鈕

    Example: 傳播達標時驗證按鈕可點擊
      Given API 回傳以下 DNS 傳播結果：
        | domain      | a_record_propagation | cname_propagation | ready_to_verify |
        | example.com | 80                   | 60                | true            |
      When 用戶點擊「檢查 DNS」
      Then 「驗證」應為 "啟用"

  Rule: 後置（視覺回饋）- 傳播不足時 應顯示提示訊息

    Example: 傳播未達標時顯示提示並停用驗證按鈕
      Given API 回傳以下 DNS 傳播結果：
        | domain      | a_record_propagation | cname_propagation | ready_to_verify |
        | example.com | 30                   | 20                | false           |
      When 用戶點擊「檢查 DNS」
      Then 頁面應顯示 "DNS 尚未傳播完成"
      And 「驗證」應為 "停用"

  # ========== 後置條件（驗證 DNS） ==========

  Rule: 後置（視覺回饋）- 驗證成功時 應顯示提示「網域驗證成功」

    Example: DNS 驗證成功時顯示提示
      Given API 回傳以下 DNS 傳播結果：
        | domain      | a_record_propagation | cname_propagation | ready_to_verify |
        | example.com | 80                   | 60                | true            |
      And API 回傳以下驗證結果：
        | domain_id  | status   |
        | dom_abc123 | VERIFIED |
      When 用戶點擊「檢查 DNS」
      And 用戶點擊「驗證」
      Then 應顯示提示 "網域驗證成功"

  Rule: 後置（視覺回饋）- 傳播不足(403)時 應顯示錯誤

    Example: DNS 傳播不足時驗證失敗
      Given API 「POST /domains/{domain_id}/verify-dns」回傳錯誤 403，訊息為 "DNS_PROPAGATION_INSUFFICIENT"
      When 用戶點擊「驗證」
      Then 應顯示錯誤 "DNS 傳播尚不足夠"

  Rule: 後置（視覺回饋）- 配額超限(403)時 應顯示錯誤

    Example: 網域配額已滿時驗證失敗
      Given API 「POST /domains/{domain_id}/verify-dns」回傳錯誤 403，訊息為 "DOMAIN_QUOTA_EXCEEDED"
      When 用戶點擊「驗證」
      Then 應顯示錯誤 "網域配額已達上限"

  Rule: 後置（導航/狀態）- 驗證成功後 狀態應更新為 VERIFIED

    Example: 驗證成功後狀態標籤更新
      Given API 回傳以下 DNS 傳播結果：
        | domain      | a_record_propagation | cname_propagation | ready_to_verify |
        | example.com | 80                   | 60                | true            |
      And API 回傳以下驗證結果：
        | domain_id  | status   |
        | dom_abc123 | VERIFIED |
      When 用戶點擊「檢查 DNS」
      And 用戶點擊「驗證」
      Then 頁面應顯示 "已驗證"
      And 「綁定網站」應可見
