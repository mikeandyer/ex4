@ignore
Feature: UpdateWordPressSiteUrl
  作為系統
  在綁定網域至網站的子流程中
  需要透過 WordPress Port 更新 WordPress 的 siteurl 與 home 為自訂網域，並執行 search-replace 替換資料庫中的舊 URL

  Background:
    Given 用戶 "Alice" 認證成功
    And 用戶 "Alice" 已註冊網域 "example.com"
    And 網域 "example.com" 已通過 DNS 驗證
    And 網域 "example.com" 的資訊為：
      | domainId | domain      | status   | cloudflareHostnameId |
      | DOM-001  | example.com | VERIFIED | cfh-001              |
    And 用戶 "Alice" 建立網站 "My Blog"
    And 事件：網站 "My Blog" 部署完成
    And 網站 "My Blog" 的資訊為：
      | websiteId | name    | status | subdomain   | containerPort | wordpressUrl                        |
      | WEB-001   | My Blog | ACTIVE | my-blog-123 | 8081          | https://my-blog-123.clouba.net |
    And 系統對網域 "example.com" 已完成新增反向代理路由

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- AddReverseProxyRoutes 步驟必須已完成

    Example: 尚未完成反向代理路由設定時無法更新 WordPress 網址
      Given 系統對網域 "example.com" 尚未完成新增反向代理路由
      When 系統對網域 "example.com" 更新 WordPress 網址
      Then 操作失敗

  Rule: 前置（狀態）- WordPress 實例必須處於運行中狀態

    Example: WordPress 不可連線時無法更新網址
      Given 網站 "WEB-001" 的 WordPress 狀態為 "unreachable"
      When 系統對網域 "example.com" 更新 WordPress 網址
      Then 操作失敗
      And 錯誤訊息應為 "WordPress is not reachable for website: WEB-001"

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 更新 WordPress 網址
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以網站 "WEB-999" 更新 WordPress 網址
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- WordPress siteurl 與 home 應更新為自訂網域 URL

    Example: 更新成功後 WordPress siteurl 與 home 應為自訂網域
      When 系統對網域 "example.com" 更新 WordPress 網址
      Then 操作成功
      When 查詢網站 "WEB-001" 的 WordPress 設定
      Then WordPress siteurl 應為 "https://example.com"
      And WordPress home 應為 "https://example.com"

  Rule: 後置（狀態）- 資料庫中所有舊子網域 URL 應已替換為新的自訂網域 URL

    Example: 更新成功後資料庫中舊 URL 應已替換
      When 系統對網域 "example.com" 更新 WordPress 網址
      Then 操作成功
      When 查詢網站 "WEB-001" 的 WordPress 設定
      Then 資料庫中不應包含 "https://my-blog-123.clouba.net"

  Rule: 後置（狀態）- Website 應寫入更新後的 wordpressUrl 與 wpAdminUrl

    Example: 更新成功後網站應記錄新的 wordpressUrl 與 wpAdminUrl
      When 系統對網域 "example.com" 更新 WordPress 網址
      Then 操作成功
      When 查詢網站 "My Blog" 的詳細資訊
      Then 回應中 wordpressUrl 應為 "https://example.com"
      And 回應中 wpAdminUrl 應為 "https://example.com/wp-admin"
