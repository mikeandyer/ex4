Feature: InstallWordPress
  作為系統
  在基礎設施配置完成後
  需要下載並安裝 WordPress 至已配置的基礎設施上

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status    | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | DEPLOYING | my-blog-123 |
    And 網站 "WEB-001" 的部署日誌為：
      | step                     | status    |
      | PROVISION_INFRASTRUCTURE | completed |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- ProvisionInfrastructure 步驟必須已完成

    Example: 前一步驟未完成時無法安裝 WordPress
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-002   | New Site | DEPLOYING | new-site-456 |
      When 系統對網站 "WEB-002" 安裝 WordPress
      Then 操作失敗

  Rule: 前置（狀態）- Website 狀態必須為 DEPLOYING

    Example: 網站狀態為 FAILED 時無法安裝 WordPress
      Given 系統中有以下網站：
        | websiteId | name     | status | subdomain    |
        | WEB-003   | Bad Site | FAILED | bad-site-789 |
      And 網站 "WEB-003" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
      When 系統對網站 "WEB-003" 安裝 WordPress
      Then 操作失敗

  Rule: 前置（狀態）- 基礎設施資源必須處於就緒狀態

    Example: 基礎設施不可連線時無法安裝 WordPress
      Given 網站 "WEB-001" 的基礎設施狀態為 "unavailable"
      When 系統對網站 "WEB-001" 安裝 WordPress
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID 且已關聯到已配置的基礎設施

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 安裝 WordPress
      Then 操作失敗

  # ========== 後置條件（透過 API 驗證） ==========

  Rule: 後置（狀態）- WordPress 安裝應完成並更新部署進度

    Example: 安裝 WordPress 成功後網站部署進度更新
      When 系統對網站 "WEB-001" 安裝 WordPress
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中應包含：
        | field              | value             |
        | currentStep        | INSTALL_WORDPRESS |
        | progressPercentage | 50                |

  Rule: 後置（狀態）- 應記錄一筆部署日誌

    Example: 安裝 WordPress 成功後記錄部署日誌
      When 系統對網站 "WEB-001" 安裝 WordPress
      Then 操作成功
      When 查詢網站 "WEB-001" 的部署日誌
      Then 日誌應包含：
        | step              | status    |
        | INSTALL_WORDPRESS | completed |
