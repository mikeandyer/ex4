Feature: InstallWordPressPipeline
  作為系統
  當父層 DeploymentPipeline 執行到 InstallWordPress 步驟時
  直接呼叫 InstallWordPressPipeline 子管線
  內部串接：CreateDatabase → DeployWordPressContainer → VerifyInstallation
  若任何步驟失敗，拋出例外由父層 DeploymentPipeline 的 HandleDeploymentFailure 處理

  # 整合測試：無（由父層 DeploymentPipeline 覆蓋）

  Rule: 管線隔離 - 完整 InstallWordPress 子管線成功

    Background:
      Given user "Alice" authenticates successfully
      And 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"
      And 已建立的網站 "My Blog" 已完成部署前置步驟至 PROVISION_INFRASTRUCTURE

    Example: 系統完成 InstallWordPress 子管線，資料庫建立、容器部署、驗證均成功
      When 系統對已建立的網站 "My Blog" 執行 InstallWordPress 子管線
      Then 操作成功
      And 已建立的網站 "My Blog" 的 dbName 應為非空值
      And 已建立的網站 "My Blog" 的 containerId 應為非空值
      And 已建立的網站 "My Blog" 的 wpStatus 應為 "running"

  Rule: 管線隔離 - 失敗處理（向上傳遞）

    Background:
      Given user "Alice" authenticates successfully
      And 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"
      And 已建立的網站 "My Blog" 已完成部署前置步驟至 PROVISION_INFRASTRUCTURE

    Example: 共享 MySQL 不可連線時子管線拋出例外
      Given 共享 MySQL 狀態為 "unavailable"
      When 系統對已建立的網站 "My Blog" 執行 InstallWordPress 子管線
      Then 操作失敗，錯誤訊息包含 "MySQL"

    Example: Docker Engine 不可用時子管線拋出例外
      Given Docker Engine 狀態為 "unavailable"
      When 系統對已建立的網站 "My Blog" 執行 InstallWordPress 子管線
      Then 操作失敗，錯誤訊息包含 "Docker"

    Example: WordPress 健康檢查失敗時子管線拋出例外
      Given WordPress 容器健康檢查狀態為 "failing"
      When 系統對已建立的網站 "My Blog" 執行 InstallWordPress 子管線
      Then 操作失敗，錯誤訊息包含 "健康檢查失敗"
