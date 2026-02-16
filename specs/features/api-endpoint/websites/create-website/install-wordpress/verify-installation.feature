Feature: VerifyInstallation
  作為系統
  基礎設施方案：本機 Docker（MacBook）+ 共享 MySQL 容器
  在安裝 WordPress 的子流程中
  需要確認 WordPress Docker 容器正常運行，透過自動分配的 port 可存取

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
    And 網站 "WEB-001" 的容器資訊為：
      | containerId | containerPort |
      | ctn-abc123  | 8081          |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- DeployWordPressContainer 步驟必須已完成

    Example: 網站尚未部署容器時無法驗證安裝
      Given 系統中有以下網站：
        | websiteId | name     | status    | subdomain    |
        | WEB-002   | New Site | DEPLOYING | new-site-456 |
      And 網站 "WEB-002" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
      And 網站 "WEB-002" 的資料庫資訊為：
        | dbName      | dbUser       | dbPassword   |
        | wp_db_002   | wp_user_002  | wp_pass_002  |
      When 系統對網站 "WEB-002" 驗證 WordPress 安裝
      Then 操作失敗

  Rule: 前置（狀態）- Website 必須已有 containerId 與 containerPort

    Example: 網站缺少 containerPort 時無法驗證安裝
      Given 系統中有以下網站：
        | websiteId | name      | status    | subdomain     |
        | WEB-003   | Bad Site  | DEPLOYING | bad-site-789  |
      And 網站 "WEB-003" 的部署日誌為：
        | step                     | status    |
        | PROVISION_INFRASTRUCTURE | completed |
      And 網站 "WEB-003" 的資料庫資訊為：
        | dbName      | dbUser       | dbPassword   |
        | wp_db_003   | wp_user_003  | wp_pass_003  |
      And 網站 "WEB-003" 的容器資訊為：
        | containerId | containerPort |
        | ctn-xyz789  |               |
      When 系統對網站 "WEB-003" 驗證 WordPress 安裝
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 驗證 WordPress 安裝
      Then 操作失敗

  # ========== 外部前置條件 ==========

  Rule: 前置（外部）- WordPress 容器必須正在運行中

    Example: 容器未運行時操作失敗
      Given 網站 "WEB-001" 的容器運行狀態為 "stopped"
      When 系統對網站 "WEB-001" 驗證 WordPress 安裝
      Then 操作失敗

  Rule: 前置（外部）- 容器 HTTP 健康檢查必須通過

    Example: 容器 HTTP 健康檢查失敗時操作失敗
      Given 網站 "WEB-001" 的容器健康檢查狀態為 "failing"
      When 系統對網站 "WEB-001" 驗證 WordPress 安裝
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Website 應寫入 wpStatus 為 running

    Example: 驗證安裝成功後網站 wpStatus 應為 running
      Given 網站 "WEB-001" 的容器運行狀態為 "running"
      When 系統對網站 "WEB-001" 驗證 WordPress 安裝
      Then 操作成功
      And 網站 "WEB-001" 的 wpStatus 應為 "running"
