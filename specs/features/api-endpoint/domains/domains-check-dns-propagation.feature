Feature: 檢查 DNS 傳播
  作為用戶
  我想要檢查 DNS 傳播狀態
  以便了解何時可以進行 DNS 驗證

  Background:
    Given 用戶 "Alice" 認證成功
    And 用戶 "Alice" 已註冊網域 "example.com"

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法檢查 DNS 傳播
      When 未認證用戶檢查網域 "example.com" 的 DNS 傳播
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須擁有該網域
    Example: 無法檢查其他用戶的網域
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 已註冊網域 "bob.com"
      When 用戶 "Alice" 檢查網域 "bob.com" 的 DNS 傳播
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網域狀態必須為 PENDING_DNS
    Example: 已驗證的網域無需再檢查傳播
      Given 網域 "example.com" 已通過 DNS 驗證
      When 用戶 "Alice" 檢查網域 "example.com" 的 DNS 傳播
      Then 操作失敗
      And 錯誤訊息應為 "domain is not in PENDING_DNS status"

  Rule: 前置（參數）- 網域 ID 為必填
    Example: 未提供網域 ID 無法檢查
      When 用戶 "Alice" 檢查 DNS 傳播但未提供網域 ID
      Then 操作失敗
      And 錯誤訊息應為 "domain_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳 A 記錄與 CNAME 記錄的傳播率
    Example: DNS 尚未傳播
      Given 網域 "example.com" 的 DNS 傳播率為 A: 0%, CNAME: 0%
      When 用戶 "Alice" 檢查網域 "example.com" 的 DNS 傳播
      Then 操作成功
      And 查詢結果應包含：
        | a_record_propagation | cname_propagation | ready_to_verify |
        | 0                    | 0                 | False           |

    Example: DNS 部分傳播但未達標
      Given 網域 "example.com" 的 DNS 傳播率為 A: 30%, CNAME: 20%
      When 用戶 "Alice" 檢查網域 "example.com" 的 DNS 傳播
      Then 操作成功
      And 查詢結果應包含：
        | a_record_propagation | cname_propagation | ready_to_verify |
        | 30                   | 20                | False           |

    Example: A 記錄傳播率達標
      Given 網域 "example.com" 的 DNS 傳播率為 A: 80%, CNAME: 30%
      When 用戶 "Alice" 檢查網域 "example.com" 的 DNS 傳播
      Then 操作成功
      And 查詢結果應包含：
        | a_record_propagation | cname_propagation | ready_to_verify |
        | 80                   | 30                | True            |

    Example: CNAME 傳播率達標
      Given 網域 "example.com" 的 DNS 傳播率為 A: 20%, CNAME: 60%
      When 用戶 "Alice" 檢查網域 "example.com" 的 DNS 傳播
      Then 操作成功
      And 查詢結果應包含：
        | a_record_propagation | cname_propagation | ready_to_verify |
        | 20                   | 60                | True            |
