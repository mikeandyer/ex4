Feature: 註冊網域
  作為用戶
  我想要註冊一個自訂網域
  以便開始 DNS 設定流程

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法註冊網域
      When 未認證用戶註冊網域 "example.com"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- 網域名稱為必填
    Example: 未提供網域名稱無法註冊
      When 用戶 "Alice" 註冊網域但未提供名稱
      Then 操作失敗
      And 錯誤訊息應為 "domain is required"

  Rule: 前置（參數）- 網域名稱必須為有效格式
    Example: 無效格式無法註冊
      When 用戶 "Alice" 註冊網域 "not-a-domain"
      Then 操作失敗
      And 錯誤訊息應為 "invalid domain format"

  Rule: 前置（狀態）- 同一網域不可被其他用戶註冊
    Example: 其他用戶已註冊的網域無法註冊
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 已註冊網域 "example.com"
      When 用戶 "Alice" 註冊網域 "example.com"
      Then 操作失敗
      And 錯誤訊息應為 "domain already registered"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 網域應被建立並提供 DNS 設定指引
    Example: 用戶註冊新網域
      When 用戶 "Alice" 註冊網域 "example.com"
      Then 操作成功
      And 網域 "example.com" 應存在於用戶 "Alice" 名下
      And 網域 "example.com" 狀態應為 "PENDING_DNS"
      And 註冊結果應包含 DNS 設定指引：
        | record_type | host        | value              |
        | A           | example.com | ingressIp          |
        | CNAME       | www         | cnameTarget        |

  Rule: 後置（狀態）- 已軟刪除的同用戶網域可重新註冊
    Example: 用戶重新註冊已刪除的網域
      Given 用戶 "Alice" 已註冊網域 "example.com"
      And 用戶 "Alice" 已刪除網域 "example.com"
      When 用戶 "Alice" 註冊網域 "example.com"
      Then 操作成功
      And 網域 "example.com" 狀態應為 "PENDING_DNS"
