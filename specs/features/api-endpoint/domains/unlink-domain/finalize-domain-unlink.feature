@ignore
Feature: FinalizeDomainUnlink
  作為系統
  在解綁網域的子流程中
  需要更新 Domain 與 Website 的解綁狀態，使 Domain 恢復為可再次綁定的 VERIFIED 狀態

  Background:
    Given 用戶 "Alice" 認證成功
    And 系統中有以下網域：
      | domainId | domain      | status | websiteId | linkedAt            |
      | DOM-001  | example.com | LINKED | WEB-001   | 2026-01-15T10:00:00 |
    And 系統中有以下網站：
      | websiteId | name    | status | subdomain   | containerPort | linkedDomain | wordpressUrl                             |
      | WEB-001   | My Blog | ACTIVE | my-blog-123 | 8081          | example.com  | https://my-blog-123.mywebsitebuilder.com |
    And 網域 "example.com" 的 RestoreWordPressSiteUrl 步驟已完成

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- RestoreWordPressSiteUrl 步驟必須已完成

    Example: 尚未還原 WordPress 網址時無法完成解綁
      Given 系統中有以下網域：
        | domainId | domain    | status | websiteId | linkedAt            |
        | DOM-002  | other.com | LINKED | WEB-002   | 2026-01-20T10:00:00 |
      And 系統中有以下網站：
        | websiteId | name       | status | subdomain      | containerPort | linkedDomain | wordpressUrl       |
        | WEB-002   | Other Blog | ACTIVE | other-blog-456 | 8082          | other.com    | https://other.com  |
      When 系統對網域 "other.com" 完成解綁
      Then 操作失敗

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 完成解綁
      Then 操作失敗

  Rule: 前置（參數）- websiteId 必須為有效的網站 ID

    Example: 網站 ID 不存在時操作失敗
      When 系統對網站 "WEB-999" 的網域完成解綁
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Domain status 應更新為 VERIFIED

    Example: 解綁完成後網域狀態應為 VERIFIED
      When 系統對網域 "example.com" 完成解綁
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 status 應為 "VERIFIED"

  Rule: 後置（狀態）- Domain 的 websiteId 應清除為 null

    Example: 解綁完成後網域的 websiteId 應為空
      When 系統對網域 "example.com" 完成解綁
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 websiteId 應為空

  Rule: 後置（狀態）- Domain 的 linkedAt 應清除為 null

    Example: 解綁完成後網域的 linkedAt 應為空
      When 系統對網域 "example.com" 完成解綁
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 linkedAt 應為空

  Rule: 後置（狀態）- Website 的 linkedDomain 應清除為 null

    Example: 解綁完成後網站的綁定網域應為空
      When 系統對網域 "example.com" 完成解綁
      Then 操作成功
      When 查詢網站 "WEB-001" 的詳細資訊
      Then 回應中 linkedDomain 應為空
