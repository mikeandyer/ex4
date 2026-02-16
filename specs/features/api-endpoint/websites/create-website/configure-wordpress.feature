Feature: ConfigureWordPress
  作為系統
  在 WordPress 安裝完成後
  需要設定 WordPress 管理員帳號、網站名稱、產業主題

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status    | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | DEPLOYING | my-blog-123 |
    And 網站 "WEB-001" 的部署日誌為：
      | step                     | status    |
      | PROVISION_INFRASTRUCTURE | completed |
      | INSTALL_WORDPRESS        | completed |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- InstallWordPress 步驟必須已完成

    Example: 前一步驟未完成時無法設定 WordPress
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-002   | New Site | DEPLOYING | new-site-456 |
      And 網站 "WEB-002" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
      When 系統對網站 "WEB-002" 設定 WordPress
      Then 操作失敗

  Rule: 前置（狀態）- Website 狀態必須為 DEPLOYING

    Example: 網站狀態為 ACTIVE 時無法設定 WordPress
      Given 系統中有以下網站：
        | websiteId | name     | status | subdomain    |
        | WEB-003   | Old Site | ACTIVE | old-site-789 |
      And 網站 "WEB-003" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
      When 系統對網站 "WEB-003" 設定 WordPress
      Then 操作失敗

  Rule: 前置（狀態）- WordPress 實例必須處於運行中狀態

    Example: WordPress 未運行時無法設定
      Given 網站 "WEB-001" 的 WordPress 狀態為 "stopped"
      When 系統對網站 "WEB-001" 設定 WordPress
      Then 操作失敗

  Rule: 前置（狀態）- 資料庫必須可連線

    Example: 資料庫不可連線時無法設定 WordPress
      Given 網站 "WEB-001" 的資料庫狀態為 "unreachable"
      When 系統對網站 "WEB-001" 設定 WordPress
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID 且 Website 必須包含 name 與 industry

    Example: 網站缺少 name 時操作失敗
      Given 系統中有以下網站：
        | websiteId | name | industry   | status    | subdomain   |
        | WEB-004   |      | TECHNOLOGY | DEPLOYING | no-name-111 |
      And 網站 "WEB-004" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
      When 系統對網站 "WEB-004" 設定 WordPress
      Then 操作失敗

  # ========== 後置條件（透過 API 驗證） ==========

  Rule: 後置（狀態）- WordPress 設定應完成並更新部署進度

    Example: 設定 WordPress 成功後網站部署進度更新
      When 系統對網站 "WEB-001" 設定 WordPress
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中應包含：
        | field              | value               |
        | currentStep        | CONFIGURE_WORDPRESS |
        | progressPercentage | 75                  |

  Rule: 後置（狀態）- 應記錄一筆部署日誌

    Example: 設定 WordPress 成功後記錄部署日誌
      When 系統對網站 "WEB-001" 設定 WordPress
      Then 操作成功
      When 查詢網站 "WEB-001" 的部署日誌
      Then 日誌應包含：
        | step                | status    |
        | CONFIGURE_WORDPRESS | completed |
