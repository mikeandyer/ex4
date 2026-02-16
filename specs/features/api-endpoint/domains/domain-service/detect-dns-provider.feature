@ignore
Feature: DetectDNSProvider
  作為系統
  在網域核心服務子系統中
  需要透過 DNS Port 查詢網域的 nameservers，偵測 DNS 供應商並回傳專屬設定指引

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- DNS Port 必須可連線

    Example: DNS Port 不可連線時偵測失敗，回傳通用指引
      Given DNS Port 狀態為 "unavailable"
      When 系統對網域 "example.com" 偵測 DNS 供應商
      Then 操作成功
      And 回應中 provider 應為 "Unknown"
      And 回應中 domain 應為 "example.com"

  Rule: 前置（參數）- domain 必須為有效的網域格式

    Example: 無效網域格式時操作失敗
      When 系統對網域 "not-a-domain" 偵測 DNS 供應商
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 應回傳供應商名稱

    Example: 偵測到已知供應商時回傳供應商名稱
      Given 網域 "example.com" 的 nameservers 為：
        | nameserver              |
        | ns1.domaincontrol.com   |
        | ns2.domaincontrol.com   |
      When 系統對網域 "example.com" 偵測 DNS 供應商
      Then 操作成功
      And 回應中 provider 應為 "GoDaddy"

  Rule: 後置（狀態）- 應回傳 nameservers 清單

    Example: 偵測成功時回傳 nameservers
      Given 網域 "example.com" 的 nameservers 為：
        | nameserver                  |
        | dns1.registrar-servers.com  |
        | dns2.registrar-servers.com  |
      When 系統對網域 "example.com" 偵測 DNS 供應商
      Then 操作成功
      And 回應中 nameservers 應包含：
        | nameserver                  |
        | dns1.registrar-servers.com  |
        | dns2.registrar-servers.com  |

  Rule: 後置（狀態）- 應回傳供應商的 DNS 設定頁面 URL

    Example: 偵測到 Namecheap 時回傳設定頁面 URL
      Given 網域 "example.com" 的 nameservers 為：
        | nameserver                  |
        | dns1.registrar-servers.com  |
        | dns2.registrar-servers.com  |
      When 系統對網域 "example.com" 偵測 DNS 供應商
      Then 操作成功
      And 回應中 provider 應為 "Namecheap"
      And 回應中 dns_settings_url 應為非空值

  Rule: 後置（狀態）- 應回傳逐步設定說明

    Example: 偵測成功時回傳 A 記錄與 CNAME 記錄的設定步驟
      Given 網域 "example.com" 的 nameservers 為：
        | nameserver              |
        | ns1.domaincontrol.com   |
        | ns2.domaincontrol.com   |
      When 系統對網域 "example.com" 偵測 DNS 供應商
      Then 操作成功
      And 回應中 instructions 應為非空值

  Rule: 後置（狀態）- 無法辨識供應商時應回傳通用設定指引

    Example: nameservers 不在已知清單中時回傳 Unknown
      Given 網域 "custom.com" 的 nameservers 為：
        | nameserver             |
        | ns1.unknown-dns.com    |
        | ns2.unknown-dns.com    |
      When 系統對網域 "custom.com" 偵測 DNS 供應商
      Then 操作成功
      And 回應中 provider 應為 "Unknown"
      And 回應中 domain 應為 "custom.com"
      And 回應中 instructions 應為非空值
