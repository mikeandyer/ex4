Feature: StartDeployment
  作為系統
  在接收到 WebsiteCreated 事件後
  需要啟動部署流程，將網站從已登記狀態轉為部署中

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status       | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | PROVISIONING | my-blog-123 |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Website 狀態必須為 PROVISIONING

    Example: 網站狀態為 DEPLOYING 時無法啟動部署
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-002   | Old Site | DEPLOYING | old-site-456 |
      When 系統接收 WebsiteCreated 並對網站 "WEB-002" 啟動部署
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統接收 WebsiteCreated 並對網站 "WEB-999" 啟動部署
      Then 操作失敗

  # ========== 後置條件（透過 API 驗證） ==========

  Rule: 後置（狀態）- Website 狀態應從 PROVISIONING 變為 DEPLOYING

    Example: 啟動部署成功後網站進入部署狀態
      When 系統接收 WebsiteCreated 並對網站 "WEB-001" 啟動部署
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中應包含：
        | field               | value            |
        | status              | DEPLOYING        |
        | currentStep         | START_DEPLOYMENT |
        | deploymentStartedAt | (已設定)         |
