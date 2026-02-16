@ignore
Feature: AddReverseProxyRoutes
  作為系統
  在綁定網域至網站的子流程中
  需要在 Nginx 反向代理中建立 server block 設定，將 root domain 與 www 子網域路由至 WordPress 容器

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

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Nginx 反向代理容器必須處於運行中且可連線

    Example: Nginx 不可連線時無法新增反向代理路由
      Given 共享 Nginx 狀態為 "unavailable"
      When 系統對網域 "example.com" 新增反向代理路由
      Then 操作失敗
      And 錯誤訊息應為 "Nginx reverse proxy is not running"

  Rule: 前置（狀態）- Website 必須已有 containerPort

    Example: 網站缺少 containerPort 時無法新增反向代理路由
      Given 網站 "My Blog" 的容器資訊為：
        | containerId | containerPort |
        | ctn-abc123  |               |
      When 系統對網域 "example.com" 新增反向代理路由
      Then 操作失敗
      And 錯誤訊息應為 "containerPort is not set for website: WEB-001"

  Rule: 前置（狀態）- 該 domain 尚未存在於 Nginx 設定中

    Example: domain 已存在於 Nginx 設定時操作失敗
      Given 共享 Nginx 中已有以下路由設定：
        | domain      |
        | example.com |
      When 系統對網域 "example.com" 新增反向代理路由
      Then 操作失敗
      And 錯誤訊息應為 "Nginx config already exists for domain: example.com"

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 新增反向代理路由
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以網站 "WEB-999" 新增反向代理路由
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Nginx 設定目錄中應新增設定檔

    Example: 新增反向代理路由成功後應建立 Nginx 設定檔
      When 系統對網域 "example.com" 新增反向代理路由
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 Nginx 設定檔 "example.com.conf" 應存在
      And 設定檔應包含 proxy_pass 至 "http://localhost:8081"

  Rule: 後置（狀態）- Nginx 應已重新載入使路由規則生效

    Example: 新增反向代理路由成功後 Nginx 應已 reload
      When 系統對網域 "example.com" 新增反向代理路由
      Then 操作成功
      And Nginx 應已重新載入
