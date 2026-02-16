@ignore
Feature: UpdateNewWordPressSiteUrl
  作為系統
  在移轉網域的子流程中
  需要更新新網站的 WordPress siteurl/home 為自訂網域 URL 並執行 search-replace
  以確保新網站的 WordPress 內部 URL 與自訂網域一致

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
    And 網域 "example.com" 的移轉步驟 "RestoreOldWordPressSiteUrl" 已完成
    And 網域 "example.com" 的移轉步驟 "AddNewWebsiteRoutes" 已完成

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- AddNewWebsiteRoutes 步驟必須已完成

    Example: AddNewWebsiteRoutes 未完成時無法更新 WordPress URL
      Given 系統中有以下網域：
        | domainId | domain   | status | websiteId |
        | DOM-002  | test.com | LINKED | WEB-001   |
      And 網域 "test.com" 的移轉步驟 "RemoveOldWebsiteRoutes" 已完成
      And 網域 "test.com" 的移轉步驟 "RestoreOldWordPressSiteUrl" 已完成
      When 系統對網域 "test.com" 更新新網站 WordPress URL
      Then 操作失敗

  Rule: 前置（狀態）- 新網站的 WordPress 實例必須處於運行中

    Example: WordPress 不可連線時無法更新 URL
      Given 網站 "WEB-002" 的 WordPress 狀態為 "unreachable"
      When 系統對網域 "example.com" 更新新網站 WordPress URL
      Then 操作失敗
      And 錯誤訊息應為 "WordPress is not reachable for website: WEB-002"

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 更新新網站 WordPress URL
      Then 操作失敗

  Rule: 前置（參數）- newWebsiteId 必須為有效的網站 ID

    Example: 新網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以新網站 "WEB-999" 更新新網站 WordPress URL
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 新網站的 WordPress siteurl/home 應更新為自訂網域 URL

    Example: 更新成功後新網站的 WordPress URL 應為自訂網域 URL
      When 系統對網域 "example.com" 更新新網站 WordPress URL
      Then 操作成功
      When 查詢網站 "WEB-002" 的詳情
      Then 網站 "WEB-002" 的 wordpressUrl 應為 "https://example.com"

  Rule: 後置（狀態）- 新網站的 wpAdminUrl 應更新為自訂網域管理後台 URL

    Example: 更新成功後新網站的 wpAdminUrl 應為自訂網域管理後台 URL
      When 系統對網域 "example.com" 更新新網站 WordPress URL
      Then 操作成功
      When 查詢網站 "WEB-002" 的詳情
      Then 網站 "WEB-002" 的 wpAdminUrl 應為 "https://example.com/wp-admin"

  Rule: 後置（狀態）- 新網站資料庫中所有子網域 URL 應已替換為自訂網域 URL

    Example: 更新成功後新網站的資料庫 URL 應已替換
      When 系統對網域 "example.com" 更新新網站 WordPress URL
      Then 操作成功
      And 網站 "WEB-002" 的資料庫中不應包含 "https://my-store-456.mywebsitebuilder.com"
