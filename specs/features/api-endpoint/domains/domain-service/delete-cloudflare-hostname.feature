@ignore
Feature: DeleteCloudflareHostname
  作為系統
  在網域核心服務子系統中
  需要透過 Cloudflare API 刪除網域的自訂主機名稱，釋放 Cloudflare 資源

  Background:
    Given 系統中有以下網域：
      | domainId | domain      | status   | cloudflareHostnameId | ingressIp    | cnameTarget         |
      | DOM-001  | example.com | VERIFIED | cf-hostname-001      | 198.51.100.1 | pointing.clouba.net |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Domain 必須有 cloudflareHostnameId

    Example: 無 cloudflareHostnameId 時跳過刪除
      Given 系統中有以下網域：
        | domainId | domain         | status      | cloudflareHostnameId | ingressIp    | cnameTarget         |
        | DOM-002  | no-hostname.com | PENDING_DNS |                      | 198.51.100.1 | pointing.clouba.net |
      When 系統對網域 "DOM-002" 刪除 Cloudflare 主機名稱
      Then 操作成功

  Rule: 前置（狀態）- Cloudflare API 必須可連線且認證有效

    Example: Cloudflare API 錯誤時記錄警告但不阻止刪除
      Given Cloudflare API 狀態為 "api_error"
      When 系統對網域 "DOM-001" 刪除 Cloudflare 主機名稱
      Then 操作成功

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 刪除 Cloudflare 主機名稱
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Cloudflare 自訂主機名稱應已刪除

    Example: 刪除成功後 cloudflareHostnameId 應清除為空
      When 系統對網域 "DOM-001" 刪除 Cloudflare 主機名稱
      Then 操作成功
      When 查詢網域 "example.com" 的詳細資訊
      Then 回應中 cloudflareHostnameId 應為空值
