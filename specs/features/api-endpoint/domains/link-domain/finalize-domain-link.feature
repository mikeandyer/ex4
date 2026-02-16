@ignore
Feature: FinalizeDomainLink
  作為系統
  在綁定網域至網站的子流程中
  需要更新 Domain 與 Website 的綁定狀態，確保系統狀態正確反映綁定關係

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
    And 系統對網域 "example.com" 已完成更新 WordPress 網址

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- UpdateWordPressSiteUrl 步驟必須已完成

    Example: 尚未完成 WordPress 網址更新時無法完成綁定
      Given 系統對網域 "example.com" 尚未完成更新 WordPress 網址
      When 系統對網域 "example.com" 完成綁定
      Then 操作失敗

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 完成綁定
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以網站 "WEB-999" 完成綁定
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Domain status 應更新為 LINKED

    Example: 完成綁定後網域狀態應為 LINKED
      When 系統對網域 "example.com" 完成綁定
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 status 應為 "LINKED"

  Rule: 後置（狀態）- Domain 應寫入 websiteId

    Example: 完成綁定後網域應記錄綁定的網站 ID
      When 系統對網域 "example.com" 完成綁定
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 websiteId 應為 "WEB-001"

  Rule: 後置（狀態）- Domain 應寫入 linkedAt

    Example: 完成綁定後網域應記錄綁定時間
      When 系統對網域 "example.com" 完成綁定
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 linkedAt 應為非空值

  Rule: 後置（狀態）- Website 應寫入 linkedDomain

    Example: 完成綁定後網站應記錄綁定的網域名稱
      When 系統對網域 "example.com" 完成綁定
      Then 操作成功
      When 查詢網站 "My Blog" 的詳細資訊
      Then 回應中 linkedDomain 應為 "example.com"
