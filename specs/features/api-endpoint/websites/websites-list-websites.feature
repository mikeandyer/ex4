@ignore
Feature: 列出網站
  作為用戶
  我想要查看所有我的網站
  以便看到它們的名稱和狀態

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法列出網站
      When 未認證用戶查詢網站列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳用戶所有網站及其狀態
    Example: 擁有多個網站的用戶可以看到全部
      Given 用戶 "Alice" 認證成功
      And 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      And 用戶 "Alice" 建立網站 "My Store"
      When 用戶 "Alice" 查詢網站列表
      Then 操作成功
      And 查詢結果應包含：
        | name     | status       |
        | My Blog  | ACTIVE       |
        | My Store | PROVISIONING |

    Example: 沒有網站的用戶看到空列表
      Given 用戶 "Alice" 認證成功
      When 用戶 "Alice" 查詢網站列表
      Then 操作成功
      And 查詢結果應為空
