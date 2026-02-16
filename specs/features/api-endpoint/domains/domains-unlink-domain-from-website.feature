Feature: 解綁網域
  作為用戶
  我想要將網域從網站解綁
  以便將網域移至其他網站或單純解除綁定

  Background:
    Given 用戶 "Alice" 認證成功
    And 用戶 "Alice" 建立網站 "My Blog"
    And 事件：網站 "My Blog" 部署完成
    And 用戶 "Alice" 已註冊網域 "example.com"
    And 網域 "example.com" 已通過 DNS 驗證
    And 網域 "example.com" 已綁定至網站 "My Blog"

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法解綁網域
      When 未認證用戶將網域 "example.com" 從網站解綁
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須擁有該網域
    Example: 無法解綁其他用戶的網域
      Given 用戶 "Bob" 認證成功
      When 用戶 "Bob" 將網域 "example.com" 從網站解綁
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網域狀態必須為 LINKED
    Example: 未綁定的網域無法解綁
      Given 用戶 "Alice" 已註冊網域 "other.com"
      And 網域 "other.com" 已通過 DNS 驗證
      When 用戶 "Alice" 將網域 "other.com" 從網站解綁
      Then 操作失敗
      And 錯誤訊息應為 "domain is not linked"

  Rule: 前置（參數）- 網域 ID 為必填
    Example: 未提供網域 ID 無法解綁
      When 用戶 "Alice" 解綁網域但未提供 ID
      Then 操作失敗
      And 錯誤訊息應為 "domain_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 網域應從網站解綁
    Example: 用戶成功解綁網域
      When 用戶 "Alice" 將網域 "example.com" 從網站解綁
      Then 操作成功
      And 網域 "example.com" 狀態應為 "VERIFIED"
      And 網域 "example.com" 應未綁定任何網站
      And 網站 "My Blog" 的綁定網域應為空
