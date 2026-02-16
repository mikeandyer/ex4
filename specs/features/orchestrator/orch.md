# Orchestration Decision

> 此文件由 00-Orchestrator-Discovery 產出。
> 01-Orchestrator-Formulation 階段讀取此文件，按照決策產出 Feature Files。

## 決策日期
2026-02-16

## 來源 ES 規格
- 父層 ES: specs/features/create-website/es.md
- 子層 ES:
  - specs/features/create-website/es.md（頂層部署流程）
  - specs/features/create-website/install-wordpress/es.md（InstallWordPress 子系統）
  - specs/features/create-website/configure-dns/es.md（ConfigureDNS 子系統）

## Pipeline 決策摘要

| Pipeline | 觸發機制 | 錯誤處理 | 步驟通訊 | 整合測試 |
|----------|---------|---------|---------|---------|
| DeploymentPipeline | 訊息佇列 | 內部捕獲 | 同步串行 | 透過父層 API |
| InstallWordPressPipeline | 直接呼叫 | 向上傳遞 | 同步串行 | 無獨立整合測試 |
| ConfigureDNSPipeline | 直接呼叫 | 向上傳遞 | 同步串行 | 無獨立整合測試 |

## Pipeline 詳細決策

### DeploymentPipeline
- **步驟序列**: StartDeployment → ProvisionInfrastructure → InstallWordPress → ConfigureWordPress → ConfigureDNS
- **觸發機制**: 訊息佇列 — CreateWebsite → WebsiteCreated 訊息入列 → Worker 消費 → StartDeployment
- **錯誤處理**: 內部捕獲 — HandleDeploymentFailure（Pipeline 自行捕獲錯誤，呼叫 Error Handler 記錄失敗狀態）
- **步驟通訊**: 同步串行（每步完成後才執行下一步，共享同一 process）
- **整合測試**: 透過父層 API — POST CreateWebsite → Pipeline 自動觸發 → GetWebsite 驗證
- **成功終態**: status=ACTIVE, currentStep=CONFIGURE_DNS, progressPercentage=100, deploymentCompletedAt=(已設定), wordpressUrl=(已設定), wpAdminUrl=(已設定), wpAdminUser=(已設定), wpAdminPassword=(已設定)
- **失敗終態**: status=FAILED, currentStep=<failedStep>, errorMessage=(已設定)
- **驗證方式**: GetWebsite, GetWebsiteLogs
- **失敗場景**:
  - 基礎設施不可連線 → 失敗於 InstallWordPress
  - WordPress/DB 不可用 → 失敗於 ConfigureWordPress
  - DNS 記錄已存在 → 失敗於 ConfigureDNS

### InstallWordPressPipeline
- **步驟序列**: CreateDatabase → DeployWordPressContainer → VerifyInstallation
- **觸發機制**: 直接呼叫 — 父層 DeploymentPipeline 的 InstallWordPress 步驟直接呼叫
- **錯誤處理**: 向上傳遞 — 拋出例外，由父層 DeploymentPipeline 捕獲並呼叫 HandleDeploymentFailure
- **步驟通訊**: 同步串行（每步完成後才執行下一步，共享同一 process）
- **整合測試**: 無獨立整合測試（由父層 DeploymentPipeline 的整合測試覆蓋）
- **成功終態**: dbName=(已設定), dbUser=(已設定), dbPassword=(已設定), containerId=(已設定), containerPort=(已設定), wpStatus=running
- **失敗終態**: 拋出例外，errorMessage 包含失敗原因
- **驗證方式**: GetWebsite
- **失敗場景**:
  - 共享 MySQL 不可連線 → 失敗於 CreateDatabase
  - Docker Engine 不可用 → 失敗於 DeployWordPressContainer
  - WordPress 健康檢查失敗 → 失敗於 VerifyInstallation

### ConfigureDNSPipeline
- **步驟序列**: CreateDNSRecord → RegisterSubdomainRoute → VerifyDNSAccess
- **觸發機制**: 直接呼叫 — 父層 DeploymentPipeline 的 ConfigureDNS 步驟直接呼叫
- **錯誤處理**: 向上傳遞 — 拋出例外，由父層 DeploymentPipeline 捕獲並呼叫 HandleDeploymentFailure
- **步驟通訊**: 同步串行（每步完成後才執行下一步，共享同一 process）
- **整合測試**: 無獨立整合測試（由父層 DeploymentPipeline 的整合測試覆蓋）
- **成功終態**: dnsRecordId=(已設定), proxyConfigPath=(已設定), wordpressUrl=(已設定), wpAdminUrl=(已設定)
- **失敗終態**: 拋出例外，errorMessage 包含失敗原因
- **驗證方式**: GetWebsite
- **失敗場景**:
  - Cloudflare API 認證失敗 → 失敗於 CreateDNSRecord
  - Cloudflare Tunnel 未運行 → 失敗於 CreateDNSRecord
  - DNS 記錄已存在 → 失敗於 CreateDNSRecord
  - Nginx 未運行 → 失敗於 RegisterSubdomainRoute
  - Nginx 路由已存在 → 失敗於 RegisterSubdomainRoute
  - DNS 存取驗證失敗 → 失敗於 VerifyDNSAccess
