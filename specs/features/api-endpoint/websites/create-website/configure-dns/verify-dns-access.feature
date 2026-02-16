Feature: VerifyDNSAccess
  作為系統
  基礎設施方案：Cloudflare DNS + Cloudflare Tunnel + 本機 Nginx 反向代理（MacBook）
  在設定 DNS 的子流程中
  需要驗證完整的 DNS 解析 → Cloudflare Tunnel → Nginx 反向代理 → WordPress 容器鏈路是否正確運作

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
    And 網站 "WEB-001" 的路由資訊為：
      | proxyConfigPath                    | wordpressUrl                             | wpAdminUrl                                       |
      | /etc/nginx/conf.d/my-blog-123.conf | https://my-blog-123.mywebsitebuilder.com | https://my-blog-123.mywebsitebuilder.com/wp-admin |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- RegisterSubdomainRoute 步驟必須已完成

    Example: 尚未註冊路由時無法驗證 DNS 存取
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
      And 網站 "WEB-002" 的 DNS 記錄資訊為：
        | dnsRecordId |
        | dns-rec-002 |
      When 系統對網站 "WEB-002" 驗證 DNS 存取
      Then 操作失敗

  Rule: 前置（狀態）- Website 必須已有 wordpressUrl

    Example: 網站缺少 wordpressUrl 時無法驗證 DNS 存取
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-003   | Bad Site | DEPLOYING | bad-site-789 |
      And 網站 "WEB-003" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
        | CONFIGURE_WORDPRESS      | completed |
      And 網站 "WEB-003" 的容器資訊為：
        | containerId | containerPort |
        | ctn-xyz789  | 8083          |
      And 網站 "WEB-003" 的 DNS 記錄資訊為：
        | dnsRecordId |
        | dns-rec-003 |
      And 網站 "WEB-003" 的路由資訊為：
        | proxyConfigPath                     | wordpressUrl | wpAdminUrl |
        | /etc/nginx/conf.d/bad-site-789.conf |              |            |
      When 系統對網站 "WEB-003" 驗證 DNS 存取
      Then 操作失敗

  Rule: 前置（狀態）- wordpressUrl 必須回應 HTTP 200

    Example: wordpressUrl 回應非 200 時驗證失敗
      Given 網站 "WEB-001" 的 wordpressUrl 回應狀態為 502
      When 系統對網站 "WEB-001" 驗證 DNS 存取
      Then 操作失敗

  Rule: 前置（狀態）- wordpressUrl 回應內容必須包含 WordPress 特徵標記

    Example: 回應不包含 WordPress 特徵標記時驗證失敗
      Given 網站 "WEB-001" 的 wordpressUrl 回應不包含 WordPress 特徵標記
      When 系統對網站 "WEB-001" 驗證 DNS 存取
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 驗證 DNS 存取
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 驗證成功表示完整鏈路健康檢查通過

    Example: 驗證 DNS 存取成功
      When 系統對網站 "WEB-001" 驗證 DNS 存取
      Then 操作成功
