Feature: 綁定網域至網站
  作為用戶
  我想要將已驗證的網域綁定至網站
  以便網站可透過自訂網域存取

  Background:
    Given 用戶 "Alice" 認證成功
    And 用戶 "Alice" 建立網站 "My Blog"
    And 事件：網站 "My Blog" 部署完成
    And 用戶 "Alice" 已註冊網域 "example.com"
    And 網域 "example.com" 已通過 DNS 驗證

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法綁定網域
      When 未認證用戶將網域 "example.com" 綁定至網站 "My Blog"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須擁有該網域
    Example: 無法綁定其他用戶的網域
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 已註冊網域 "bob.com"
      And 網域 "bob.com" 已通過 DNS 驗證
      When 用戶 "Alice" 將網域 "bob.com" 綁定至網站 "My Blog"
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 用戶必須擁有該網站
    Example: 無法綁定至其他用戶的網站
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 建立網站 "Bob's Site"
      And 事件：網站 "Bob's Site" 部署完成
      When 用戶 "Alice" 將網域 "example.com" 綁定至網站 "Bob's Site"
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網域狀態必須為 VERIFIED
    Example: 未驗證的網域無法綁定
      Given 用戶 "Alice" 已註冊網域 "pending.com"
      When 用戶 "Alice" 將網域 "pending.com" 綁定至網站 "My Blog"
      Then 操作失敗
      And 錯誤訊息應為 "domain is not verified"

  Rule: 前置（狀態）- 網站狀態必須為 ACTIVE
    Example: 非 ACTIVE 的網站無法綁定網域
      Given 用戶 "Alice" 建立網站 "New Site"
      When 用戶 "Alice" 將網域 "example.com" 綁定至網站 "New Site"
      Then 操作失敗
      And 錯誤訊息應為 "website is not active"

  Rule: 前置（狀態）- 網站尚未綁定其他網域
    Example: 已有綁定網域的網站無法再綁定
      Given 用戶 "Alice" 已註冊網域 "first.com"
      And 網域 "first.com" 已通過 DNS 驗證
      And 網域 "first.com" 已綁定至網站 "My Blog"
      When 用戶 "Alice" 將網域 "example.com" 綁定至網站 "My Blog"
      Then 操作失敗
      And 錯誤訊息應為 "website already has a linked domain"

  Rule: 前置（參數）- 必要參數必須提供
    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 用戶 "Alice" 以下列資料綁定網域：
        | domain_id   | website_id   |
        | <domain_id> | <website_id> |
      Then 操作失敗
      And 錯誤訊息應為 "<error_message>"

      Examples:
        | 缺少參數   | domain_id | website_id | error_message              |
        | domain_id  |           | ws_001     | domain_id is required      |
        | website_id | dom_001   |            | website_id is required     |

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 網域應綁定至網站
    Example: 用戶成功綁定網域至網站
      When 用戶 "Alice" 將網域 "example.com" 綁定至網站 "My Blog"
      Then 操作成功
      And 網域 "example.com" 狀態應為 "LINKED"
      And 網域 "example.com" 應綁定至網站 "My Blog"
      And 網站 "My Blog" 的綁定網域應為 "example.com"
