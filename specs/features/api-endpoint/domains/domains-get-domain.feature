Feature: 取得網域詳情
  作為用戶
  我想要取得特定網域的完整詳情
  以便查看其狀態、錯誤訊息和 DNS 設定指引

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法查看網域
      Given 用戶 "Alice" 已註冊網域 "example.com"
      When 未認證用戶查詢網域 "example.com"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須為網域擁有者
    Example: 無法查看其他用戶的網域
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 已註冊網域 "bob.com"
      When 用戶 "Alice" 查詢網域 "bob.com"
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網域必須存在
    Example: 無法查看不存在的網域
      When 用戶 "Alice" 查詢 id 為 "non-existent-id" 的網域
      Then 操作失敗
      And 錯誤訊息應為 "not found"

  Rule: 前置（參數）- 網域 ID 為必填
    Example: 未提供 ID 無法查詢網域
      When 用戶 "Alice" 查詢網域但未提供 id
      Then 操作失敗
      And 錯誤訊息應為 "domain_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳完整網域資訊
    Example: 查看 PENDING_DNS 狀態的網域含設定指引
      Given 用戶 "Alice" 已註冊網域 "example.com"
      When 用戶 "Alice" 查詢網域 "example.com"
      Then 操作成功
      And 查詢結果應包含：
        | field  | value       |
        | domain | example.com |
        | status | PENDING_DNS |
      And 查詢結果應包含 DNS 設定指引

    Example: 查看 VERIFIED 狀態的網域
      Given 用戶 "Alice" 已註冊網域 "example.com"
      And 網域 "example.com" 已通過 DNS 驗證
      When 用戶 "Alice" 查詢網域 "example.com"
      Then 操作成功
      And 查詢結果應包含：
        | field       | value       |
        | domain      | example.com |
        | status      | VERIFIED    |
        | verified_at |             |

    Example: 查看 LINKED 狀態的網域含綁定資訊
      Given 用戶 "Alice" 已註冊網域 "example.com"
      And 網域 "example.com" 已通過 DNS 驗證
      And 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      And 網域 "example.com" 已綁定至網站 "My Blog"
      When 用戶 "Alice" 查詢網域 "example.com"
      Then 操作成功
      And 查詢結果應包含：
        | field        | value       |
        | domain       | example.com |
        | status       | LINKED      |
        | website_name | My Blog     |
        | linked_at    |             |
