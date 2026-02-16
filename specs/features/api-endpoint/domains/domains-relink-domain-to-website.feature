Feature: 移轉網域至其他網站
  作為用戶
  我想要將已綁定的網域移轉至另一個網站
  以便一步完成網域移轉而不需手動解綁再綁定

  Background:
    Given 用戶 "Alice" 認證成功
    And 用戶 "Alice" 建立網站 "My Blog"
    And 事件：網站 "My Blog" 部署完成
    And 用戶 "Alice" 建立網站 "My Store"
    And 事件：網站 "My Store" 部署完成
    And 用戶 "Alice" 已註冊網域 "example.com"
    And 網域 "example.com" 已通過 DNS 驗證
    And 網域 "example.com" 已綁定至網站 "My Blog"

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法移轉網域
      When 未認證用戶將網域 "example.com" 移轉至網站 "My Store"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須擁有該網域
    Example: 無法移轉其他用戶的網域
      Given 用戶 "Bob" 認證成功
      When 用戶 "Bob" 將網域 "example.com" 移轉至網站 "My Store"
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 用戶必須擁有目標網站
    Example: 無法移轉至其他用戶的網站
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 建立網站 "Bob's Site"
      And 事件：網站 "Bob's Site" 部署完成
      When 用戶 "Alice" 將網域 "example.com" 移轉至網站 "Bob's Site"
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網域狀態必須為 LINKED
    Example: 未綁定的網域無法移轉
      Given 用戶 "Alice" 已註冊網域 "other.com"
      And 網域 "other.com" 已通過 DNS 驗證
      When 用戶 "Alice" 將網域 "other.com" 移轉至網站 "My Store"
      Then 操作失敗
      And 錯誤訊息應為 "domain is not linked"

  Rule: 前置（狀態）- 目標網站狀態必須為 ACTIVE
    Example: 非 ACTIVE 的目標網站無法接收網域
      Given 用戶 "Alice" 建立網站 "New Site"
      When 用戶 "Alice" 將網域 "example.com" 移轉至網站 "New Site"
      Then 操作失敗
      And 錯誤訊息應為 "website is not active"

  Rule: 前置（狀態）- 目標網站尚未綁定其他網域
    Example: 已有綁定網域的目標網站無法接收
      Given 用戶 "Alice" 已註冊網域 "store.com"
      And 網域 "store.com" 已通過 DNS 驗證
      And 網域 "store.com" 已綁定至網站 "My Store"
      When 用戶 "Alice" 將網域 "example.com" 移轉至網站 "My Store"
      Then 操作失敗
      And 錯誤訊息應為 "website already has a linked domain"

  Rule: 前置（狀態）- 目標網站不可與目前綁定的網站相同
    Example: 無法移轉至同一個網站
      When 用戶 "Alice" 將網域 "example.com" 移轉至網站 "My Blog"
      Then 操作失敗
      And 錯誤訊息應為 "target website is the same as current"

  Rule: 前置（參數）- 必要參數必須提供
    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 用戶 "Alice" 以下列資料移轉網域：
        | domain_id   | new_website_id   |
        | <domain_id> | <new_website_id> |
      Then 操作失敗
      And 錯誤訊息應為 "<error_message>"

      Examples:
        | 缺少參數       | domain_id | new_website_id | error_message                  |
        | domain_id      |           | ws_002         | domain_id is required          |
        | new_website_id | dom_001   |                | new_website_id is required     |

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 網域應移轉至新網站
    Example: 用戶成功移轉網域
      When 用戶 "Alice" 將網域 "example.com" 移轉至網站 "My Store"
      Then 操作成功
      And 網域 "example.com" 狀態應為 "LINKED"
      And 網域 "example.com" 應綁定至網站 "My Store"
      And 網站 "My Store" 的綁定網域應為 "example.com"
      And 網站 "My Blog" 的綁定網域應為空
