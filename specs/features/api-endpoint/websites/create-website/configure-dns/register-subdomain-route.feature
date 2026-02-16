Feature: RegisterSubdomainRoute
  作為系統
  基礎設施方案：Cloudflare DNS + Cloudflare Tunnel + 本機 Nginx 反向代理（MacBook）
  在設定 DNS 的子流程中
  需要在共享 Nginx 反向代理中建立 server block 設定，將子網域路由至 WordPress 容器，並生成網站 URL

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status    | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | DEPLOYING | my-blog-123 |
    And 網站 "WEB-001" 的部署日誌為：
      | step                     | status    |
      | PROVISION_INFRASTRUCTURE | completed |
      | INSTALL_WORDPRESS        | completed |
      | CONFIGURE_WORDPRESS      | completed |
    And 網站 "WEB-001" 的容器資訊為：
      | containerId | containerPort |
      | ctn-abc123  | 8081          |
    And 網站 "WEB-001" 的 DNS 記錄資訊為：
      | dnsRecordId |
      | dns-rec-001 |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- CreateDNSRecord 步驟必須已完成

    Example: 尚未建立 DNS 記錄時無法註冊路由
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-002   | New Site | DEPLOYING | new-site-456 |
      And 網站 "WEB-002" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
        | CONFIGURE_WORDPRESS      | completed |
      And 網站 "WEB-002" 的容器資訊為：
        | containerId | containerPort |
        | ctn-def456  | 8082          |
      When 系統對網站 "WEB-002" 註冊子網域路由
      Then 操作失敗

  Rule: 前置（狀態）- 共享 Nginx 反向代理容器必須處於運行中且可連線

    Example: Nginx 不可連線時無法註冊路由
      Given 共享 Nginx 狀態為 "unavailable"
      When 系統對網站 "WEB-001" 註冊子網域路由
      Then 操作失敗

  Rule: 前置（狀態）- Website 必須已有 containerPort

    Example: 網站缺少 containerPort 時無法註冊路由
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-003   | Bad Site | DEPLOYING | bad-site-789 |
      And 網站 "WEB-003" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
        | CONFIGURE_WORDPRESS      | completed |
      And 網站 "WEB-003" 的 DNS 記錄資訊為：
        | dnsRecordId |
        | dns-rec-003 |
      And 網站 "WEB-003" 的容器資訊為：
        | containerId | containerPort |
        | ctn-xyz789  |               |
      When 系統對網站 "WEB-003" 註冊子網域路由
      Then 操作失敗

  Rule: 前置（狀態）- subdomain 尚未存在於 Nginx 設定中

    Example: subdomain 已存在於 Nginx 設定時操作失敗
      Given 共享 Nginx 中已有以下路由設定：
        | subdomain   |
        | my-blog-123 |
      When 系統對網站 "WEB-001" 註冊子網域路由
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 註冊子網域路由
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Website 應寫入 proxyConfigPath

    Example: 註冊路由成功後網站應記錄 proxyConfigPath
      When 系統對網站 "WEB-001" 註冊子網域路由
      Then 操作成功
      And 網站 "WEB-001" 的 proxyConfigPath 應為非空值

  Rule: 後置（狀態）- Website 應寫入 wordpressUrl

    Example: 註冊路由成功後網站應記錄 wordpressUrl
      When 系統對網站 "WEB-001" 註冊子網域路由
      Then 操作成功
      And 網站 "WEB-001" 的 wordpressUrl 應為非空值

  Rule: 後置（狀態）- Website 應寫入 wpAdminUrl

    Example: 註冊路由成功後網站應記錄 wpAdminUrl
      When 系統對網站 "WEB-001" 註冊子網域路由
      Then 操作成功
      And 網站 "WEB-001" 的 wpAdminUrl 應為非空值
