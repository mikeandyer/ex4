Feature: DeploymentPipeline
  作為系統
  當使用者透過 POST /api/v1/websites 建立網站後
  系統自動執行完整部署流程（DeploymentPipelineService）
  內部串接：StartDeployment → ProvisionInfrastructure → InstallWordPress → ConfigureWordPress → ConfigureDNS
  若任何步驟失敗，內部自動呼叫 HandleDeploymentFailure 記錄錯誤
  最終透過 GET /api/v1/websites/{id} 驗證結果

  # ========== 整合測試：POST /api/v1/websites → 自動部署 ==========
  # 驗證 API 建立網站後自動觸發部署流程的完整串接

  Rule: 整合流程 - POST /api/v1/websites 建立網站後自動完成部署

    Example: 使用者建立網站後，系統自動完成部署，最終狀態為 ACTIVE
      Given user "Alice" authenticates successfully
      When user "Alice" creates a website with the following details:
        | name               | My Blog    |
        | industry           | TECHNOLOGY |
        | cpu                | 2          |
        | memory             | 4GB        |
        | storage            | 20GB       |
        | infrastructureType | kubernetes |
      Then the operation succeeds
      # 透過 GET /api/v1/websites/{id} 驗證自動部署結果
      When user "Alice" queries website "My Blog"
      Then 回應中應包含：
        | field                 | value         |
        | status                | ACTIVE        |
        | currentStep           | CONFIGURE_DNS |
        | progressPercentage    | 100           |
        | deploymentStartedAt   | (已設定)      |
        | deploymentCompletedAt | (已設定)      |
        | wordpressUrl          | (已設定)      |
        | wpAdminUrl            | (已設定)      |
        | wpAdminUser           | (已設定)      |
        | wpAdminPassword       | (已設定)      |

  # ========== 管線隔離測試：直接測試 DeploymentPipelineService ==========
  # 以下測試直接建立網站記錄（不透過 API），避免觸發自動部署，
  # 以便在部署前設定 Fake 狀態來測試各種失敗場景。

  Rule: 管線隔離 - 完整部署流程成功

    Background:
      Given user "Alice" authenticates successfully
      And 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"

    Example: 系統完成完整部署流程，最終狀態為 ACTIVE
      When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作成功
      # 透過 GET /api/v1/websites/{id} 驗證最終狀態
      When user "Alice" queries website "My Blog"
      Then 回應中應包含：
        | field                 | value         |
        | status                | ACTIVE        |
        | currentStep           | CONFIGURE_DNS |
        | progressPercentage    | 100           |
        | deploymentStartedAt   | (已設定)      |
        | deploymentCompletedAt | (已設定)      |
        | wordpressUrl          | (已設定)      |
        | wpAdminUrl            | (已設定)      |
        | wpAdminUser           | (已設定)      |
        | wpAdminPassword       | (已設定)      |

    Example: 完整部署流程成功後記錄所有步驟的部署日誌
      When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作成功
      # 透過 GET /api/v1/websites/{id}/logs?type=deployment 驗證日誌
      When 查詢已建立的網站 "My Blog" 的部署日誌
      Then 日誌應包含：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | completed |
        | CONFIGURE_WORDPRESS      | completed |
        | CONFIGURE_DNS            | completed |

  Rule: 管線隔離 - 失敗處理

    Background:
      Given user "Alice" authenticates successfully
      And 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"

    Example: 基礎設施不可連線時部署流程自動記錄錯誤，網站狀態為 FAILED
      Given 已建立的網站 "My Blog" 的基礎設施狀態為 "unavailable"
      When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作成功
      # 透過 GET /api/v1/websites/{id} 驗證最終狀態
      When user "Alice" queries website "My Blog"
      Then 回應中應包含：
        | field        | value             |
        | status       | FAILED            |
        | currentStep  | INSTALL_WORDPRESS |
        | errorMessage | (已設定)          |

    Example: 資料庫不可連線時部署流程自動記錄錯誤，網站狀態為 FAILED
      Given 已建立的網站 "My Blog" 的資料庫狀態為 "unreachable"
      When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作成功
      # 透過 GET /api/v1/websites/{id} 驗證最終狀態
      When user "Alice" queries website "My Blog"
      Then 回應中應包含：
        | field        | value               |
        | status       | FAILED              |
        | currentStep  | CONFIGURE_WORDPRESS |
        | errorMessage | (已設定)            |

    Example: DNS 記錄已存在時部署流程自動記錄錯誤，網站狀態為 FAILED
      Given 已建立的網站 "My Blog" 的子網域已有 DNS 記錄
      When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作成功
      # 透過 GET /api/v1/websites/{id} 驗證最終狀態
      When user "Alice" queries website "My Blog"
      Then 回應中應包含：
        | field        | value         |
        | status       | FAILED        |
        | currentStep  | CONFIGURE_DNS |
        | errorMessage | (已設定)      |

    Example: 基礎設施不可用時記錄已完成步驟和失敗步驟的日誌
      Given 已建立的網站 "My Blog" 的基礎設施狀態為 "unavailable"
      When 系統對已建立的網站 "My Blog" 執行部署流程，CPU 2 核、記憶體 "4GB"、儲存 "20GB"，類型 "kubernetes"
      Then 操作成功
      # 透過 GET /api/v1/websites/{id}/logs?type=deployment 驗證日誌
      When 查詢已建立的網站 "My Blog" 的部署日誌
      Then 日誌應包含：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
        | INSTALL_WORDPRESS        | failed    |
