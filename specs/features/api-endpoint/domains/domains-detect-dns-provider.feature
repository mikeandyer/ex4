Feature: 偵測 DNS 供應商
  作為用戶
  我想要偵測網域的 DNS 供應商
  以便取得供應商專屬的 DNS 設定指引

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法偵測供應商
      When 未認證用戶偵測網域 "example.com" 的 DNS 供應商
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- 網域名稱為必填
    Example: 未提供網域名稱無法偵測
      When 用戶 "Alice" 偵測 DNS 供應商但未提供網域
      Then 操作失敗
      And 錯誤訊息應為 "domain is required"

  Rule: 前置（參數）- 網域名稱必須為有效格式
    Example: 無效格式無法偵測
      When 用戶 "Alice" 偵測網域 "not-a-domain" 的 DNS 供應商
      Then 操作失敗
      And 錯誤訊息應為 "invalid domain format"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳偵測到的供應商資訊
    Example: 偵測到已知供應商
      Given 網域 "example.com" 的 nameservers 指向 "GoDaddy"
      When 用戶 "Alice" 偵測網域 "example.com" 的 DNS 供應商
      Then 操作成功
      And 查詢結果應包含：
        | field            | description |
        | domain           | example.com |
        | provider         | GoDaddy     |
        | dns_settings_url |             |
        | instructions     |             |

  Rule: 後置（回應）- 無法辨識時應回傳通用指引
    Example: 未知供應商
      Given 網域 "custom.com" 的 nameservers 指向 "Unknown"
      When 用戶 "Alice" 偵測網域 "custom.com" 的 DNS 供應商
      Then 操作成功
      And 查詢結果應包含：
        | field    | description  |
        | domain   | custom.com   |
        | provider | Unknown      |
