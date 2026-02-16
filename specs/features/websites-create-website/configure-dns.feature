Feature: ConfigureDNS
  作為系統
  在 WordPress 設定完成後
  需要將子網域對應至部署完成的 WordPress 網站，建立 DNS 記錄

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

  Rule: 前置（狀態）- ConfigureWordPress 步驟必須已完成

    Example: 前一步驟未完成時無法設定 DNS
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-002   | New Site | DEPLOYING | new-site-456 |
      And 網站 "WEB-002" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
      When 系統對網站 "WEB-002" 設定 DNS
      Then 操作失敗

  Rule: 前置（狀態）- Website 狀態必須為 DEPLOYING

    Example: 網站狀態為 ACTIVE 時無法設定 DNS
      Given 系統中有以下網站：
        | websiteId | name     | status | subdomain    |
        | WEB-003   | Old Site | ACTIVE | old-site-789 |
      And 網站 "WEB-003" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
        | CONFIGURE_WORDPRESS      | completed |
      When 系統對網站 "WEB-003" 設定 DNS
      Then 操作失敗

  Rule: 前置（狀態）- Website 的 subdomain 不可為空

    Example: subdomain 為空時無法設定 DNS
      Given 系統中有以下網站：
        | websiteId | name   | status    | subdomain |
        | WEB-004   | No Sub | DEPLOYING |           |
      And 網站 "WEB-004" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
        | CONFIGURE_WORDPRESS      | completed |
      When 系統對網站 "WEB-004" 設定 DNS
      Then 操作失敗

  Rule: 前置（參數）- subdomain 不可與系統中已有的 DNS 記錄衝突

    Example: subdomain 已被佔用時操作失敗
      Given 系統中已有以下 DNS 記錄：
        | subdomain   |
        | my-blog-123 |
      When 系統對網站 "WEB-001" 設定 DNS
      Then 操作失敗

  # ========== 後置條件（透過 API 驗證） ==========

  Rule: 後置（狀態）- Website 狀態應從 DEPLOYING 變為 ACTIVE

    Example: 設定 DNS 成功後網站部署完成
      When 系統對網站 "WEB-001" 設定 DNS
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中應包含：
        | field                 | value         |
        | status                | ACTIVE        |
        | currentStep           | CONFIGURE_DNS |
        | progressPercentage    | 100           |
        | deploymentCompletedAt | (已設定)      |

  Rule: 後置（狀態）- Website 應記錄網站 URL 與管理員憑證

    Example: 設定 DNS 成功後網站 URL 與管理員資訊已設定
      When 系統對網站 "WEB-001" 設定 DNS
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中應包含：
        | field           | value    |
        | wordpressUrl    | (已設定) |
        | wpAdminUrl      | (已設定) |
        | wpAdminUser     | (已設定) |
        | wpAdminPassword | (已設定) |

  Rule: 後置（狀態）- 應記錄一筆部署日誌

    Example: 設定 DNS 成功後記錄部署日誌
      When 系統對網站 "WEB-001" 設定 DNS
      Then 操作成功
      When 查詢網站 "WEB-001" 的部署日誌
      Then 日誌應包含：
        | step          | status    |
        | CONFIGURE_DNS | completed |
