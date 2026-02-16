Feature: 驗證 DNS
  作為用戶
  我想要驗證我的 DNS 設定
  以便系統建立 Cloudflare 主機名稱並啟用 SSL

  Background:
    Given 用戶 "Alice" 認證成功
    And 用戶 "Alice" 已註冊網域 "example.com"

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法驗證 DNS
      When 未認證用戶驗證網域 "example.com" 的 DNS
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須擁有該網域
    Example: 無法驗證其他用戶的網域
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 已註冊網域 "bob.com"
      When 用戶 "Alice" 驗證網域 "bob.com" 的 DNS
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網域狀態必須為 PENDING_DNS
    Example: 已驗證的網域無法再次驗證
      Given 網域 "example.com" 已通過 DNS 驗證
      When 用戶 "Alice" 驗證網域 "example.com" 的 DNS
      Then 操作失敗
      And 錯誤訊息應為 "domain is not in PENDING_DNS status"

  Rule: 前置（狀態）- DNS 傳播率必須達 50% 以上
    Example: DNS 傳播率不足時無法驗證
      Given 網域 "example.com" 的 DNS 傳播率為 A: 30%, CNAME: 20%
      When 用戶 "Alice" 驗證網域 "example.com" 的 DNS
      Then 操作失敗
      And 錯誤訊息應為 "DNS propagation insufficient: A record 30%, CNAME 20%"

  Rule: 前置（狀態）- 網域配額不可超限
    Example: 已達配額上限時無法驗證新網域
      Given 用戶 "Alice" 擁有 0 個付費網站
      And 用戶 "Alice" 已驗證 2 個網域
      When 用戶 "Alice" 驗證網域 "example.com" 的 DNS
      Then 操作失敗
      And 錯誤訊息應為 "domain quota exceeded: 2/2 verified domains"

  Rule: 前置（參數）- 網域 ID 為必填
    Example: 未提供網域 ID 無法驗證
      When 用戶 "Alice" 驗證網域但未提供 ID
      Then 操作失敗
      And 錯誤訊息應為 "domain_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 網域應通過驗證並建立 Cloudflare 主機名稱
    Example: A 記錄傳播率達標時驗證成功
      Given 網域 "example.com" 的 DNS 傳播率為 A: 80%, CNAME: 30%
      When 用戶 "Alice" 驗證網域 "example.com" 的 DNS
      Then 操作成功
      And 網域 "example.com" 狀態應為 "VERIFIED"
      And 網域 "example.com" 應有 Cloudflare 主機名稱

    Example: CNAME 傳播率達標時驗證成功
      Given 網域 "example.com" 的 DNS 傳播率為 A: 20%, CNAME: 60%
      When 用戶 "Alice" 驗證網域 "example.com" 的 DNS
      Then 操作成功
      And 網域 "example.com" 狀態應為 "VERIFIED"

  Rule: 後置（狀態）- 付費網站應增加配額
    Example: 擁有付費網站的用戶有更多配額
      Given 用戶 "Alice" 擁有 1 個付費網站
      And 用戶 "Alice" 已驗證 2 個網域
      And 網域 "example.com" 的 DNS 傳播率為 A: 80%, CNAME: 80%
      When 用戶 "Alice" 驗證網域 "example.com" 的 DNS
      Then 操作成功
      And 網域 "example.com" 狀態應為 "VERIFIED"
