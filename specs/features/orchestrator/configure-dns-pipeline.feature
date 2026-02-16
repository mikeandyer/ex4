Feature: ConfigureDNSPipeline
  作為系統
  當父層 DeploymentPipeline 執行到 ConfigureDNS 步驟時
  直接呼叫 ConfigureDNSPipeline 子管線
  內部串接：CreateDNSRecord → RegisterSubdomainRoute → VerifyDNSAccess
  若任何步驟失敗，拋出例外由父層 DeploymentPipeline 的 HandleDeploymentFailure 處理

  # 整合測試：無（由父層 DeploymentPipeline 覆蓋）

  Rule: 管線隔離 - 完整 ConfigureDNS 子管線成功

    Background:
      Given user "Alice" authenticates successfully
      And 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"
      And 已建立的網站 "My Blog" 已完成部署前置步驟至 CONFIGURE_WORDPRESS

    Example: 系統完成 ConfigureDNS 子管線，DNS 記錄建立、路由註冊、存取驗證均成功
      When 系統對已建立的網站 "My Blog" 執行 ConfigureDNS 子管線
      Then 操作成功
      And 已建立的網站 "My Blog" 的 dnsRecordId 應為非空值
      And 已建立的網站 "My Blog" 的 wordpressUrl 應為非空值
      And 已建立的網站 "My Blog" 的 wpAdminUrl 應為非空值

  Rule: 管線隔離 - 失敗處理（向上傳遞）

    Background:
      Given user "Alice" authenticates successfully
      And 使用者 "Alice" 已建立網站，名稱 "My Blog"，產業 "TECHNOLOGY"
      And 已建立的網站 "My Blog" 已完成部署前置步驟至 CONFIGURE_WORDPRESS

    Example: Cloudflare API 認證失敗時子管線拋出例外
      Given Cloudflare API 狀態為 "auth_failed"
      When 系統對已建立的網站 "My Blog" 執行 ConfigureDNS 子管線
      Then 操作失敗，錯誤訊息包含 "Cloudflare API"

    Example: Cloudflare Tunnel 未運行時子管線拋出例外
      Given Cloudflare Tunnel 狀態為 "unavailable"
      When 系統對已建立的網站 "My Blog" 執行 ConfigureDNS 子管線
      Then 操作失敗，錯誤訊息包含 "Tunnel"

    Example: DNS 記錄已存在時子管線拋出例外
      Given 已建立的網站 "My Blog" 的子網域已有 DNS 記錄
      When 系統對已建立的網站 "My Blog" 執行 ConfigureDNS 子管線
      Then 操作失敗，錯誤訊息包含 "DNS 記錄已存在"

    Example: Nginx 反向代理未運行時子管線拋出例外
      Given 共享 Nginx 狀態為 "unavailable"
      When 系統對已建立的網站 "My Blog" 執行 ConfigureDNS 子管線
      Then 操作失敗，錯誤訊息包含 "Nginx"

    Example: Nginx 路由已存在時子管線拋出例外
      Given 已建立的網站 "My Blog" 的子網域已有 Nginx 路由設定
      When 系統對已建立的網站 "My Blog" 執行 ConfigureDNS 子管線
      Then 操作失敗，錯誤訊息包含 "路由設定已存在"

    Example: DNS 存取驗證失敗時子管線拋出例外
      Given 已建立的網站 "My Blog" 的 DNS 存取驗證狀態為 "failing"
      When 系統對已建立的網站 "My Blog" 執行 ConfigureDNS 子管線
      Then 操作失敗，錯誤訊息包含 "回應狀態碼"
