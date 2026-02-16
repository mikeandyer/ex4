@ignore
Feature: AddNewWebsiteRoutes
  作為系統
  在移轉網域的子流程中
  需要在 Nginx 反向代理中建立新網站的 server block 設定
  將自訂網域和 www 子網域轉發至新網站的 WordPress 容器 port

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

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- RestoreOldWordPressSiteUrl 步驟必須已完成

    Example: RestoreOldWordPressSiteUrl 未完成時無法建立新路由
      Given 系統中有以下網域：
        | domainId | domain   | status | websiteId |
        | DOM-002  | test.com | LINKED | WEB-001   |
      And 網域 "test.com" 的移轉步驟 "RemoveOldWebsiteRoutes" 已完成
      When 系統對網域 "test.com" 建立新網站路由
      Then 操作失敗

  Rule: 前置（狀態）- Nginx 反向代理容器必須處於運行中

    Example: Nginx 不可連線時無法建立新路由
      Given 共享 Nginx 狀態為 "unavailable"
      When 系統對網域 "example.com" 建立新網站路由
      Then 操作失敗
      And 錯誤訊息應為 "Nginx reverse proxy is not running"

  Rule: 前置（狀態）- 新網站必須已有 containerPort

    Example: 新網站缺少 containerPort 時無法建立路由
      Given 系統中有以下網站：
        | websiteId | name       | status | subdomain      | containerPort |
        | WEB-003   | Empty Port | ACTIVE | empty-port-789 |               |
      When 系統對網域 "example.com" 以新網站 "WEB-003" 建立新網站路由
      Then 操作失敗
      And 錯誤訊息應為 "containerPort is not set for website: WEB-003"

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 建立新網站路由
      Then 操作失敗

  Rule: 前置（參數）- newWebsiteId 必須為有效的網站 ID

    Example: 新網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以新網站 "WEB-999" 建立新網站路由
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Nginx 設定目錄中應新增新網站的 domain.conf

    Example: 建立路由成功後應有新的 Nginx 設定檔
      When 系統對網域 "example.com" 建立新網站路由
      Then 操作成功
      When 查詢共享 Nginx 中網域 "example.com" 的路由設定
      Then 該路由設定應存在
      And proxy_pass 應指向 "http://localhost:8082"

  Rule: 後置（狀態）- Nginx 應已重新載入

    Example: 建立路由成功後 Nginx 應已重新載入
      When 系統對網域 "example.com" 建立新網站路由
      Then 操作成功
      And Nginx 應已重新載入
