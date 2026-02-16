Feature: 列出網域
  作為用戶
  我想要查看所有我的網域
  以便總覽它們的狀態和綁定資訊

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法列出網域
      When 未認證用戶查詢網域列表
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應回傳用戶所有網域及其狀態
    Example: 擁有多個網域的用戶可以看到全部
      Given 用戶 "Alice" 認證成功
      And 用戶 "Alice" 已註冊網域 "example.com"
      And 網域 "example.com" 已通過 DNS 驗證
      And 用戶 "Alice" 已註冊網域 "mysite.com"
      When 用戶 "Alice" 查詢網域列表
      Then 操作成功
      And 查詢結果應包含：
        | domain      | status      |
        | example.com | VERIFIED    |
        | mysite.com  | PENDING_DNS |

    Example: 綁定至網站的網域顯示網站名稱
      Given 用戶 "Alice" 認證成功
      And 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      And 用戶 "Alice" 已註冊網域 "example.com"
      And 網域 "example.com" 已通過 DNS 驗證
      And 網域 "example.com" 已綁定至網站 "My Blog"
      When 用戶 "Alice" 查詢網域列表
      Then 操作成功
      And 查詢結果應包含：
        | domain      | status | website_name |
        | example.com | LINKED | My Blog      |

    Example: 沒有網域的用戶看到空列表
      Given 用戶 "Alice" 認證成功
      When 用戶 "Alice" 查詢網域列表
      Then 操作成功
      And 查詢結果應為空
