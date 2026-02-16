@ignore
Feature: CreateCloudflareHostname
  作為系統
  在網域核心服務子系統中
  需要透過 Cloudflare API 為網域的 www 子網域建立自訂主機名稱，啟用 SSL 證書

  Background:
    Given 系統中有以下網域：
      | domainId | domain      | status      | ingressIp    | cnameTarget         |
      | DOM-001  | example.com | PENDING_DNS | 198.51.100.1 | pointing.clouba.net |
    And 網域 "example.com" 的 DNS 傳播率為 A: 80%, CNAME: 30%

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Domain status 必須為 PENDING_DNS

    Example: 網域狀態非 PENDING_DNS 時無法建立主機名稱
      Given 系統中有以下網域：
        | domainId | domain       | status   | ingressIp    | cnameTarget         |
        | DOM-002  | verified.com | VERIFIED | 198.51.100.1 | pointing.clouba.net |
      When 系統對網域 "DOM-002" 建立 Cloudflare 主機名稱
      Then 操作失敗

  Rule: 前置（狀態）- DNS 傳播率已達 50% 以上

    Example: DNS 傳播率皆未達標時無法建立主機名稱
      Given 系統中有以下網域：
        | domainId | domain     | status      | ingressIp    | cnameTarget         |
        | DOM-003  | low-dns.com | PENDING_DNS | 198.51.100.1 | pointing.clouba.net |
      And 網域 "low-dns.com" 的 DNS 傳播率為 A: 30%, CNAME: 20%
      When 系統對網域 "DOM-003" 建立 Cloudflare 主機名稱
      Then 操作失敗

  Rule: 前置（狀態）- 網域配額未超限

    Example: 網域配額已滿時無法建立主機名稱
      Given 用戶的網域配額已滿
      When 系統對網域 "DOM-001" 建立 Cloudflare 主機名稱
      Then 操作失敗

  Rule: 前置（狀態）- Cloudflare API 必須可連線且認證有效

    Example: Cloudflare API 認證失敗時無法建立主機名稱
      Given Cloudflare API 狀態為 "auth_failed"
      When 系統對網域 "DOM-001" 建立 Cloudflare 主機名稱
      Then 操作失敗
      And 錯誤訊息應為 "Cloudflare API authentication failed"

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 建立 Cloudflare 主機名稱
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Cloudflare 應建立自訂主機名稱

    Example: 建立成功後 Domain 應記錄 cloudflareHostnameId
      When 系統對網域 "DOM-001" 建立 Cloudflare 主機名稱
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 cloudflareHostnameId 應為非空值

  Rule: 後置（狀態）- Domain status 應更新為 VERIFIED

    Example: 建立成功後網域狀態應為 VERIFIED
      When 系統對網域 "DOM-001" 建立 Cloudflare 主機名稱
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 status 應為 "VERIFIED"

  Rule: 後置（狀態）- Domain 應寫入 verifiedAt

    Example: 建立成功後網域應記錄驗證時間
      When 系統對網域 "DOM-001" 建立 Cloudflare 主機名稱
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 verifiedAt 應為非空值

  Rule: 後置（狀態）- Cloudflare API 回傳非預期錯誤時應拋出錯誤

    Example: Cloudflare API 回傳錯誤時操作失敗
      Given Cloudflare API 狀態為 "api_error"
      And Cloudflare API 錯誤訊息為 "rate limit exceeded"
      When 系統對網域 "DOM-001" 建立 Cloudflare 主機名稱
      Then 操作失敗
      And 錯誤訊息應為 "Cloudflare API error: rate limit exceeded"
