Feature: 刪除網域
  作為用戶
  我想要刪除不再需要的網域
  以便釋放配額

  Background:
    Given 用戶 "Alice" 認證成功
    And 用戶 "Alice" 已註冊網域 "example.com"

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法刪除網域
      When 未認證用戶刪除網域 "example.com"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須擁有該網域
    Example: 無法刪除其他用戶的網域
      Given 用戶 "Bob" 認證成功
      When 用戶 "Bob" 刪除網域 "example.com"
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網域不可處於 LINKED 狀態
    Example: 已綁定的網域須先解綁才能刪除
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      And 網域 "example.com" 已通過 DNS 驗證
      And 網域 "example.com" 已綁定至網站 "My Blog"
      When 用戶 "Alice" 刪除網域 "example.com"
      Then 操作失敗
      And 錯誤訊息應為 "domain must be unlinked before deletion"

  Rule: 前置（參數）- 網域 ID 為必填
    Example: 未提供網域 ID 無法刪除
      When 用戶 "Alice" 刪除網域但未提供 ID
      Then 操作失敗
      And 錯誤訊息應為 "domain_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 網域應被軟刪除
    Example: 用戶刪除 PENDING_DNS 狀態的網域
      When 用戶 "Alice" 刪除網域 "example.com"
      Then 操作成功
      And 網域 "example.com" 應不存在於用戶 "Alice" 名下

    Example: 用戶刪除 VERIFIED 狀態的網域並清除 Cloudflare 主機名稱
      Given 網域 "example.com" 已通過 DNS 驗證
      When 用戶 "Alice" 刪除網域 "example.com"
      Then 操作成功
      And 網域 "example.com" 應不存在於用戶 "Alice" 名下
      And 網域 "example.com" 的 Cloudflare 主機名稱應被清除
