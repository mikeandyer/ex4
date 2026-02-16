@ignore
Feature: TransferDomainBinding
  作為系統
  在移轉網域的子流程中
  需要原子性地更新 Domain 的 websiteId 指向新網站、更新 linkedAt、清除舊網站的 linkedDomain、設定新網站的 linkedDomain
  以確保 Domain 與兩個 Website 的綁定關係在資料庫層面一致更新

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
    And 網域 "example.com" 的移轉步驟 "UpdateNewWordPressSiteUrl" 已完成

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- UpdateNewWordPressSiteUrl 步驟必須已完成

    Example: UpdateNewWordPressSiteUrl 未完成時無法移轉綁定
      Given 系統中有以下網域：
        | domainId | domain   | status | websiteId |
        | DOM-002  | test.com | LINKED | WEB-001   |
      And 網域 "test.com" 的移轉步驟 "RemoveOldWebsiteRoutes" 已完成
      And 網域 "test.com" 的移轉步驟 "RestoreOldWordPressSiteUrl" 已完成
      And 網域 "test.com" 的移轉步驟 "AddNewWebsiteRoutes" 已完成
      When 系統對網域 "test.com" 移轉綁定
      Then 操作失敗

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 移轉綁定
      Then 操作失敗

  Rule: 前置（參數）- oldWebsiteId 必須為有效的網站 ID

    Example: 舊網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以舊網站 "WEB-999" 移轉綁定
      Then 操作失敗

  Rule: 前置（參數）- newWebsiteId 必須為有效的網站 ID

    Example: 新網站 ID 不存在時操作失敗
      When 系統對網域 "example.com" 以新網站 "WEB-999" 移轉綁定
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Domain 的 websiteId 應更新為新網站 ID

    Example: 移轉成功後 Domain 應指向新網站
      When 系統對網域 "example.com" 移轉綁定
      Then 操作成功
      When 查詢網域 "example.com" 的詳情
      Then 網域 "example.com" 的 websiteId 應為 "WEB-002"

  Rule: 後置（狀態）- Domain 的 linkedAt 應更新為當前時間

    Example: 移轉成功後 Domain 的 linkedAt 應已更新
      When 系統對網域 "example.com" 移轉綁定
      Then 操作成功
      When 查詢網域 "example.com" 的詳情
      Then 網域 "example.com" 的 linkedAt 應為非空值

  Rule: 後置（狀態）- Domain status 應保持 LINKED

    Example: 移轉成功後 Domain 狀態應維持 LINKED
      When 系統對網域 "example.com" 移轉綁定
      Then 操作成功
      When 查詢網域 "example.com" 的詳情
      Then 網域 "example.com" 的 status 應為 "LINKED"

  Rule: 後置（狀態）- 舊 Website 的 linkedDomain 應清除為 null

    Example: 移轉成功後舊網站的 linkedDomain 應已清除
      When 系統對網域 "example.com" 移轉綁定
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳情
      Then 網站 "WEB-001" 的 linkedDomain 應為空值

  Rule: 後置（狀態）- 新 Website 的 linkedDomain 應設為網域名稱

    Example: 移轉成功後新網站的 linkedDomain 應已設定
      When 系統對網域 "example.com" 移轉綁定
      Then 操作成功
      When 查詢網站 "WEB-002" 的詳情
      Then 網站 "WEB-002" 的 linkedDomain 應為 "example.com"
