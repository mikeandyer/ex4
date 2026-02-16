@ignore
Feature: 取得網站詳情
  作為用戶
  我想要取得特定網站的完整詳情
  以便查看其設定、狀態和憑證

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法查看網站
      Given 用戶 "Alice" 建立網站 "My Blog"
      When 未認證用戶查詢網站 "My Blog"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須為網站擁有者
    Example: 無法查看其他用戶的網站
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 建立網站 "Bob's Site"
      When 用戶 "Alice" 查詢網站 "Bob's Site"
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網站必須存在
    Example: 無法查看不存在的網站
      When 用戶 "Alice" 查詢 id 為 "non-existent-id" 的網站
      Then 操作失敗
      And 錯誤訊息應為 "not found"

  Rule: 前置（參數）- 網站 ID 為必填
    Example: 未提供 ID 無法查詢網站
      When 用戶 "Alice" 查詢網站但未提供 id
      Then 操作失敗
      And 錯誤訊息應為 "websiteId is required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 應根據狀態回傳完整網站詳情
    Example: 用戶查看佈建中的網站
      Given 用戶 "Alice" 建立網站 "My Blog"
      When 用戶 "Alice" 查詢網站 "My Blog"
      Then 操作成功
      And 查詢結果應包含：
        | field              | description        |
        | id                 | 網站識別碼         |
        | name               | My Blog            |
        | subdomain          | 自動產生的子網域   |
        | status             | PROVISIONING       |
        | currentStep        | 目前部署步驟       |
        | progressPercentage | 介於 0 到 100      |
        | createdAt          | 建立時間戳         |

    Example: 用戶查看部署中的網站
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 開始部署
      When 用戶 "Alice" 查詢網站 "My Blog"
      Then 操作成功
      And 查詢結果應包含：
        | field               | description        |
        | status              | DEPLOYING          |
        | currentStep         | 目前部署步驟       |
        | progressPercentage  | 介於 0 到 100      |
        | deploymentStartedAt | 部署開始時間戳     |

    Example: 用戶查看已啟用的網站含憑證
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      When 用戶 "Alice" 查詢網站 "My Blog"
      Then 操作成功
      And 查詢結果應包含：
        | field                 | description        |
        | name                  | My Blog            |
        | status                | ACTIVE             |
        | progressPercentage    | 100                |
        | wordpressUrl          | WordPress 網站網址 |
        | wpAdminUrl            | WP 管理後台網址    |
        | wpAdminUser           | WP 管理員帳號      |
        | deploymentCompletedAt | 完成時間戳         |

    Example: 用戶查看失敗的網站含錯誤訊息
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署失敗，錯誤為 "Resource limit exceeded"
      When 用戶 "Alice" 查詢網站 "My Blog"
      Then 操作成功
      And 查詢結果應包含：
        | field        | value                   |
        | status       | FAILED                  |
        | errorMessage | Resource limit exceeded |

    Example: 用戶查看已暫停的網站
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      And 網站 "My Blog" 已被暫停
      When 用戶 "Alice" 查詢網站 "My Blog"
      Then 操作成功
      And 查詢結果應包含：
        | field  | value     |
        | status | SUSPENDED |
