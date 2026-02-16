@ignore
Feature: RemoveOldWebsiteRoutes
  作為系統
  在移轉網域的子流程中
  需要從 Nginx 反向代理中移除舊網站的自訂網域 server block 設定檔
  以確保流量不再導向舊網站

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

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Nginx 反向代理容器必須處於運行中且可連線

    Example: Nginx 不可連線時無法移除路由
      Given 共享 Nginx 狀態為 "unavailable"
      When 系統對網域 "example.com" 移除舊網站路由
      Then 操作失敗
      And 錯誤訊息應為 "Nginx reverse proxy is not running"

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 移除舊網站路由
      Then 操作失敗

  Rule: 前置（參數）- oldWebsiteId 必須為有效的網站 ID

    Example: 舊網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以舊網站 "WEB-999" 移除舊網站路由
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 舊網站的 Nginx 設定應已刪除

    Example: 移除路由成功後舊網站的 Nginx 設定應不存在
      When 系統對網域 "example.com" 移除舊網站路由
      Then 操作成功
      When 查詢共享 Nginx 中網域 "example.com" 的路由設定
      Then 該路由設定應不存在

  Rule: 後置（狀態）- Nginx 應已重新載入

    Example: 移除路由成功後 Nginx 應已重新載入
      When 系統對網域 "example.com" 移除舊網站路由
      Then 操作成功
      And Nginx 應已重新載入
