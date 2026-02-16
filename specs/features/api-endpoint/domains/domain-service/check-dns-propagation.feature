@ignore
Feature: CheckDNSPropagation
  作為系統
  在網域核心服務子系統中
  需要透過 DNS Port 平行查詢多個公開 DNS 解析器，確認 A 記錄與 CNAME 記錄的傳播率

  Background:
    Given 系統中有以下網域：
      | domainId | domain      | status      | ingressIp    | cnameTarget         |
      | DOM-001  | example.com | PENDING_DNS | 198.51.100.1 | pointing.clouba.net |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- Domain 必須存在且 status 為 PENDING_DNS

    Example: 網域狀態非 PENDING_DNS 時操作失敗
      Given 系統中有以下網域：
        | domainId | domain     | status   | ingressIp    | cnameTarget         |
        | DOM-002  | verified.com | VERIFIED | 198.51.100.1 | pointing.clouba.net |
      When 系統對網域 "DOM-002" 檢查 DNS 傳播
      Then 操作失敗

  Rule: 前置（狀態）- DNS Port 必須可連線

    Example: DNS Port 不可連線時操作失敗
      Given DNS Port 狀態為 "unavailable"
      When 系統對網域 "DOM-001" 檢查 DNS 傳播
      Then 操作失敗

  Rule: 前置（參數）- domainId 必須為有效的網域 ID

    Example: 網域 ID 不存在時操作失敗
      When 系統對網域 "DOM-999" 檢查 DNS 傳播
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 應回傳 A 記錄傳播率

    Example: A 記錄已傳播時回傳正確傳播率
      Given 網域 "example.com" 的 DNS 傳播率為 A: 80%, CNAME: 30%
      When 系統對網域 "DOM-001" 檢查 DNS 傳播
      Then 操作成功
      And 回應中 a_record_propagation 應為 80

  Rule: 後置（狀態）- 應回傳 CNAME 記錄傳播率

    Example: CNAME 記錄已傳播時回傳正確傳播率
      Given 網域 "example.com" 的 DNS 傳播率為 A: 20%, CNAME: 60%
      When 系統對網域 "DOM-001" 檢查 DNS 傳播
      Then 操作成功
      And 回應中 cname_propagation 應為 60

  Rule: 後置（狀態）- 應回傳 readyToVerify 為 A 記錄或 CNAME 記錄任一傳播率大於等於 50%

    Example: A 記錄傳播率達標時 readyToVerify 為 True
      Given 網域 "example.com" 的 DNS 傳播率為 A: 80%, CNAME: 30%
      When 系統對網域 "DOM-001" 檢查 DNS 傳播
      Then 操作成功
      And 回應中 ready_to_verify 應為 True

    Example: CNAME 傳播率達標時 readyToVerify 為 True
      Given 網域 "example.com" 的 DNS 傳播率為 A: 20%, CNAME: 60%
      When 系統對網域 "DOM-001" 檢查 DNS 傳播
      Then 操作成功
      And 回應中 ready_to_verify 應為 True

    Example: 傳播率皆未達標時 readyToVerify 為 False
      Given 網域 "example.com" 的 DNS 傳播率為 A: 30%, CNAME: 20%
      When 系統對網域 "DOM-001" 檢查 DNS 傳播
      Then 操作成功
      And 回應中 ready_to_verify 應為 False

  Rule: 後置（狀態）- DNS 查詢超時時以已成功查詢的解析器為分母計算

    Example: 部分解析器超時時仍回傳傳播率
      Given 網域 "example.com" 的 DNS 查詢有 3 個解析器超時
      And 網域 "example.com" 的 DNS 傳播率為 A: 70%, CNAME: 40%
      When 系統對網域 "DOM-001" 檢查 DNS 傳播
      Then 操作成功
      And 回應中 a_record_propagation 應為 70
      And 回應中 cname_propagation 應為 40
