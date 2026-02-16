@ignore
Feature: RemoveReverseProxyRoutes
  作為系統
  基礎設施方案：Nginx 反向代理路由移除
  在解綁網域的子流程中
  需要從 Nginx 反向代理中移除自訂網域的 server block 設定檔，並重新載入 Nginx 使路由失效

  Background:
    Given 用戶 "Alice" 認證成功
    And 系統中有以下網域：
      | domainId | domain      | status | websiteId | linkedAt            |
      | DOM-001  | example.com | LINKED | WEB-001   | 2026-01-15T10:00:00 |
    And 系統中有以下網站：
      | websiteId | name    | status | subdomain   | containerPort | linkedDomain | wordpressUrl        |
      | WEB-001   | My Blog | ACTIVE | my-blog-123 | 8081          | example.com  | https://example.com |
    And 共享 Nginx 中已有以下路由設定：
      | domain      |
      | example.com |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Nginx 反向代理容器必須處於運行中且可連線

    Example: Nginx 不可連線時無法移除路由
      Given 共享 Nginx 狀態為 "unavailable"
      When 系統對網域 "example.com" 移除反向代理路由
      Then 操作失敗
      And 錯誤訊息應為 "Nginx reverse proxy is not running"

  Rule: 前置（狀態）- 該 domain 的 Nginx 設定檔必須存在

    Example: 設定檔不存在時記錄警告但繼續流程
      Given 共享 Nginx 中無 "example.com" 的路由設定
      When 系統對網域 "example.com" 移除反向代理路由
      Then 操作成功

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 移除反向代理路由
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 的網域移除反向代理路由
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Nginx 設定目錄中的設定檔應已刪除

    Example: 移除路由成功後 Nginx 設定檔應不存在
      When 系統對網域 "example.com" 移除反向代理路由
      Then 操作成功
      When 查詢共享 Nginx 中 "example.com" 的路由設定
      Then 回應中該路由設定應不存在

  Rule: 後置（狀態）- Nginx 應已重新載入使路由規則失效

    Example: 移除路由成功後 Nginx 應已重新載入
      When 系統對網域 "example.com" 移除反向代理路由
      Then 操作成功
      When 查詢共享 Nginx 的重新載入狀態
      Then 回應中 reloaded 應為 true
