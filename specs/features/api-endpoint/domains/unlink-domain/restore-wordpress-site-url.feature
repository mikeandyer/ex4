@ignore
Feature: RestoreWordPressSiteUrl
  作為系統
  基礎設施方案：WordPress wp-cli URL 還原
  在解綁網域的子流程中
  需要透過 WordPress Port 還原網站的 siteurl 與 home 為子網域 URL，並執行 search-replace 將資料庫中所有自訂網域 URL 替換回子網域 URL

  Background:
    Given 用戶 "Alice" 認證成功
    And 系統中有以下網域：
      | domainId | domain      | status | websiteId | linkedAt            |
      | DOM-001  | example.com | LINKED | WEB-001   | 2026-01-15T10:00:00 |
    And 系統中有以下網站：
      | websiteId | name    | status | subdomain   | containerPort | linkedDomain | wordpressUrl        |
      | WEB-001   | My Blog | ACTIVE | my-blog-123 | 8081          | example.com  | https://example.com |
    And 網域 "example.com" 的 RemoveReverseProxyRoutes 步驟已完成

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- RemoveReverseProxyRoutes 步驟必須已完成

    Example: 尚未移除反向代理路由時無法還原 WordPress URL
      Given 系統中有以下網域：
        | domainId | domain    | status | websiteId | linkedAt            |
        | DOM-002  | other.com | LINKED | WEB-002   | 2026-01-20T10:00:00 |
      And 系統中有以下網站：
        | websiteId | name      | status | subdomain    | containerPort | linkedDomain | wordpressUrl       |
        | WEB-002   | Other Blog | ACTIVE | other-blog-456 | 8082          | other.com    | https://other.com |
      When 系統對網域 "other.com" 還原 WordPress 網址
      Then 操作失敗

  Rule: 前置（狀態）- WordPress 實例必須處於運行中狀態

    Example: WordPress 不可連線時無法還原網址
      Given 網站 "WEB-001" 的 WordPress 狀態為 "unavailable"
      When 系統對網域 "example.com" 還原 WordPress 網址
      Then 操作失敗
      And 錯誤訊息應為 "WordPress is not reachable for website: WEB-001"

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 還原 WordPress 網址
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 的網域還原 WordPress 網址
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- WordPress siteurl 應還原為子網域 URL

    Example: 還原成功後 WordPress siteurl 應為子網域 URL
      When 系統對網域 "example.com" 還原 WordPress 網址
      Then 操作成功
      When 查詢網站 "WEB-001" 的 WordPress 設定
      Then 回應中 siteurl 應為 "https://my-blog-123.mywebsitebuilder.com"

  Rule: 後置（狀態）- WordPress home 應還原為子網域 URL

    Example: 還原成功後 WordPress home 應為子網域 URL
      When 系統對網域 "example.com" 還原 WordPress 網址
      Then 操作成功
      When 查詢網站 "WEB-001" 的 WordPress 設定
      Then 回應中 home 應為 "https://my-blog-123.mywebsitebuilder.com"

  Rule: 後置（狀態）- Website 應寫入還原後的 wordpressUrl

    Example: 還原成功後網站應記錄還原後的 wordpressUrl
      When 系統對網域 "example.com" 還原 WordPress 網址
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中 wordpressUrl 應為 "https://my-blog-123.mywebsitebuilder.com"

  Rule: 後置（狀態）- Website 應寫入還原後的 wpAdminUrl

    Example: 還原成功後網站應記錄還原後的 wpAdminUrl
      When 系統對網域 "example.com" 還原 WordPress 網址
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中 wpAdminUrl 應為 "https://my-blog-123.mywebsitebuilder.com/wp-admin"
