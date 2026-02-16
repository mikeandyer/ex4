Feature: 取得移轉進度
  作為用戶
  我想要即時取得網域移轉操作的進度
  以便了解移轉流程的執行狀態

  Background:
    Given 用戶 "Alice" 認證成功
    And 用戶 "Alice" 已註冊網域 "example.com"

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法訂閱進度
      When 未認證用戶訂閱網域 "example.com" 的移轉進度
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須擁有該網域
    Example: 無法訂閱其他用戶的網域進度
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 已註冊網域 "bob.com"
      When 用戶 "Alice" 訂閱網域 "bob.com" 的移轉進度
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（參數）- 網域 ID 為必填
    Example: 未提供網域 ID 無法訂閱
      When 用戶 "Alice" 訂閱移轉進度但未提供網域 ID
      Then 操作失敗
      And 錯誤訊息應為 "domain_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應透過 SSE 串流推送移轉進度
    Example: 用戶訂閱移轉進度
      Given 網域 "example.com" 已通過 DNS 驗證
      And 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      And 網域 "example.com" 已綁定至網站 "My Blog"
      And 用戶 "Alice" 建立網站 "My Store"
      And 事件：網站 "My Store" 部署完成
      And 用戶 "Alice" 將網域 "example.com" 移轉至網站 "My Store"
      When 用戶 "Alice" 訂閱網域 "example.com" 的移轉進度
      Then 操作成功
      And SSE 串流應包含進度事件：
        | field               | description  |
        | current_step        | 目前步驟名稱 |
        | progress_percentage | 進度百分比   |
        | status              | 操作狀態     |
