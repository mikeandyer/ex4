Feature: ProvisionInfrastructure
  作為系統
  在部署流程啟動後
  需要為 WordPress 網站配置基礎設施資源（命名空間、運算資源、儲存空間）

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status    | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | DEPLOYING | my-blog-123 |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Website 狀態必須為 DEPLOYING

    Example: 網站狀態為 ACTIVE 時無法配置基礎設施
      Given 系統中有以下網站：
        | websiteId | name     | status | subdomain    |
        | WEB-002   | Old Site | ACTIVE | old-site-456 |
      When 系統對網站 "WEB-002" 配置基礎設施，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 配置基礎設施，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作失敗

  Rule: 前置（參數）- resourceSpec 必須包含 CPU、記憶體、儲存空間的具體配額

    Example: 資源規格不完整時操作失敗
      When 系統對網站 "WEB-001" 配置基礎設施，CPU 0 核、記憶體 ""、儲存 ""，類型 "kubernetes"
      Then 操作失敗

  Rule: 前置（參數）- infrastructureType 必須為系統支援的類型

    Example: 不支援的基礎設施類型時操作失敗
      When 系統對網站 "WEB-001" 配置基礎設施，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "unsupported_type"
      Then 操作失敗

  # ========== 後置條件（透過 API 驗證） ==========

  Rule: 後置（狀態）- 基礎設施配置應完成並更新部署進度

    Example: 配置基礎設施成功後網站部署進度更新
      When 系統對網站 "WEB-001" 配置基礎設施，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中應包含：
        | field              | value                    |
        | currentStep        | PROVISION_INFRASTRUCTURE |
        | progressPercentage | 25                       |

  Rule: 後置（狀態）- 應記錄一筆部署日誌

    Example: 配置基礎設施成功後記錄部署日誌
      When 系統對網站 "WEB-001" 配置基礎設施，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作成功
      When 查詢網站 "WEB-001" 的部署日誌
      Then 日誌應包含：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
