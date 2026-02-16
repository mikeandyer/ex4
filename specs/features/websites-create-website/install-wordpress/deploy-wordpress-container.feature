Feature: DeployWordPressContainer
  作為系統
  基礎設施方案：本機 Docker（MacBook）+ 共享 MySQL 容器
  在安裝 WordPress 的子流程中
  需要從本機 Docker Engine 拉取 WordPress 官方 image 並啟動容器，連接到共享 MySQL 容器中已建立的資料庫，port 由系統自動分配

  Background:
    Given 系統中有以下網站：
      | websiteId | name    | industry   | status    | subdomain   |
      | WEB-001   | My Blog | TECHNOLOGY | DEPLOYING | my-blog-123 |
    And 網站 "WEB-001" 的部署日誌為：
      | step                     | status    |
      | PROVISION_INFRASTRUCTURE | completed |
    And 網站 "WEB-001" 的資料庫資訊為：
      | dbName      | dbUser       | dbPassword   |
      | wp_db_001   | wp_user_001  | wp_pass_001  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- CreateDatabase 步驟必須已完成且 Website 已有資料庫資訊

    Example: 網站尚未建立資料庫時無法部署容器
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-002   | New Site | DEPLOYING | new-site-456 |
      And 網站 "WEB-002" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
      When 系統對網站 "WEB-002" 部署 WordPress 容器
      Then 操作失敗

  Rule: 前置（狀態）- 共享 MySQL 容器必須可連線

    Example: MySQL 不可連線時無法部署容器
      Given 共享 MySQL 狀態為 "unavailable"
      When 系統對網站 "WEB-001" 部署 WordPress 容器
      Then 操作失敗

  Rule: 前置（狀態）- Docker Engine 必須處於運行中狀態

    Example: Docker Engine 未運行時無法部署容器
      Given Docker Engine 狀態為 "unavailable"
      When 系統對網站 "WEB-001" 部署 WordPress 容器
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 部署 WordPress 容器
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Website 應寫入 containerId

    Example: 部署容器成功後網站應記錄 containerId
      When 系統對網站 "WEB-001" 部署 WordPress 容器
      Then 操作成功
      And 網站 "WEB-001" 的 containerId 應為非空值

  Rule: 後置（狀態）- Website 應寫入 containerPort

    Example: 部署容器成功後網站應記錄 containerPort
      When 系統對網站 "WEB-001" 部署 WordPress 容器
      Then 操作成功
      And 網站 "WEB-001" 的 containerPort 應為非空值
