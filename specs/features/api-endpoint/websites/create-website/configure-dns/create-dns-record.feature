Feature: CreateDNSRecord
  作為系統
  基礎設施方案：Cloudflare DNS + Cloudflare Tunnel + 本機 Nginx 反向代理（MacBook）
  在設定 DNS 的子流程中
  需要透過 Cloudflare API 建立 CNAME DNS 記錄，將子網域指向 Cloudflare Tunnel

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status    | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | DEPLOYING | my-blog-123 |
    And 網站 "WEB-001" 的部署日誌為：
      | step                     | status    |
      | PROVISION_INFRASTRUCTURE | completed |
      | INSTALL_WORDPRESS        | completed |
      | CONFIGURE_WORDPRESS      | completed |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Cloudflare API 必須可連線且認證有效

    Example: Cloudflare API 認證失敗時無法建立 DNS 記錄
      Given Cloudflare API 狀態為 "auth_failed"
      When 系統對網站 "WEB-001" 建立 DNS 記錄
      Then 操作失敗

  Rule: 前置（狀態）- Cloudflare Tunnel 必須處於運行中

    Example: Cloudflare Tunnel 未運行時無法建立 DNS 記錄
      Given Cloudflare Tunnel 狀態為 "unavailable"
      When 系統對網站 "WEB-001" 建立 DNS 記錄
      Then 操作失敗

  Rule: 前置（狀態）- Website 的 subdomain 不可為空

    Example: subdomain 為空時無法建立 DNS 記錄
      Given 系統中有以下網站：
        | websiteId | name   | status    | subdomain |
        | WEB-002   | No Sub | DEPLOYING |           |
      And 網站 "WEB-002" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
        | CONFIGURE_WORDPRESS      | completed |
      When 系統對網站 "WEB-002" 建立 DNS 記錄
      Then 操作失敗

  Rule: 前置（狀態）- subdomain 在 Cloudflare DNS zone 中尚未存在同名記錄

    Example: subdomain 已存在於 DNS zone 時操作失敗
      Given Cloudflare DNS zone 中已有以下記錄：
        | subdomain   |
        | my-blog-123 |
      When 系統對網站 "WEB-001" 建立 DNS 記錄
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 建立 DNS 記錄
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Website 應寫入 dnsRecordId

    Example: 建立 DNS 記錄成功後網站應記錄 dnsRecordId
      When 系統對網站 "WEB-001" 建立 DNS 記錄
      Then 操作成功
      And 網站 "WEB-001" 的 dnsRecordId 應為非空值
