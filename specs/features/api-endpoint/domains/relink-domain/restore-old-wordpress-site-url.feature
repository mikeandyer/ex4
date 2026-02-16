@ignore
Feature: RestoreOldWordPressSiteUrl
  作為系統
  在移轉網域的子流程中
  需要還原舊網站的 WordPress siteurl/home 為子網域 URL 並執行 search-replace
  以確保舊網站在移轉後仍可透過子網域正常存取

  Background:
    Given 系統中有以下網域：
      | domainId | domain      | status | websiteId |
      | DOM-001  | example.com | LINKED | WEB-001   |
    And 系統中有以下網站：
      | websiteId | name     | status | subdomain    | containerPort | linkedDomain | wordpressUrl        |
      | WEB-001   | My Blog  | ACTIVE | my-blog-123  | 8081          | example.com  | https://example.com |
      | WEB-002   | My Store | ACTIVE | my-store-456 | 8082          |              |                     |
    And 共享 Nginx 中已有以下路由設定：
      | domain      |
      | example.com |
    And 網域 "example.com" 的移轉步驟 "RemoveOldWebsiteRoutes" 已完成

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- RemoveOldWebsiteRoutes 步驟必須已完成

    Example: RemoveOldWebsiteRoutes 未完成時無法還原 WordPress URL
      Given 系統中有以下網域：
        | domainId | domain     | status | websiteId |
        | DOM-002  | test.com   | LINKED | WEB-001   |
      When 系統對網域 "test.com" 還原舊網站 WordPress URL
      Then 操作失敗

  Rule: 前置（狀態）- 舊網站的 WordPress 實例必須處於運行中

    Example: WordPress 不可連線時無法還原 URL
      Given 網站 "WEB-001" 的 WordPress 狀態為 "unreachable"
      When 系統對網域 "example.com" 還原舊網站 WordPress URL
      Then 操作失敗
      And 錯誤訊息應為 "WordPress is not reachable for website: WEB-001"

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 還原舊網站 WordPress URL
      Then 操作失敗

  Rule: 前置（參數）- oldWebsiteId 必須為有效的網站 ID

    Example: 舊網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以舊網站 "WEB-999" 還原舊網站 WordPress URL
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 舊網站的 WordPress siteurl/home 應還原為子網域 URL

    Example: 還原成功後舊網站的 WordPress URL 應為子網域 URL
      When 系統對網域 "example.com" 還原舊網站 WordPress URL
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳情
      Then 網站 "WEB-001" 的 wordpressUrl 應為 "https://my-blog-123.mywebsitebuilder.com"

  Rule: 後置（狀態）- 舊網站的 wpAdminUrl 應還原為子網域管理後台 URL

    Example: 還原成功後舊網站的 wpAdminUrl 應為子網域管理後台 URL
      When 系統對網域 "example.com" 還原舊網站 WordPress URL
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳情
      Then 網站 "WEB-001" 的 wpAdminUrl 應為 "https://my-blog-123.mywebsitebuilder.com/wp-admin"

  Rule: 後置（狀態）- 舊網站資料庫中所有自訂網域 URL 應已替換回子網域 URL

    Example: 還原成功後舊網站的資料庫 URL 應已替換
      When 系統對網域 "example.com" 還原舊網站 WordPress URL
      Then 操作成功
      And 網站 "WEB-001" 的資料庫中不應包含 "https://example.com"
