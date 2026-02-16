@ignore
Feature: 取得網站日誌
  作為用戶
  我想要查看我的網站日誌
  以便排除問題並監控部署與運行狀態

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法查看日誌
      Given 用戶 "Alice" 建立網站 "My Blog"
      When 未認證用戶查詢網站 "My Blog" 的日誌
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須為網站擁有者
    Example: 無法查看其他用戶的網站日誌
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 建立網站 "Bob's Site"
      When 用戶 "Alice" 查詢網站 "Bob's Site" 的日誌
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（參數）- 網站 ID 為必填
    Example: 未提供網站 ID 無法查詢日誌
      When 用戶 "Alice" 查詢日誌但未提供 websiteId
      Then 操作失敗
      And 錯誤訊息應為 "websiteId is required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 預設應回傳所有日誌
    Example: 用戶查看已啟用網站的所有日誌
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      When 用戶 "Alice" 查詢網站 "My Blog" 的日誌
      Then 操作成功
      And 查詢結果應包含：
        | field | description          |
        | logs  | 按時間排序的日誌項目 |
        | total | 日誌總筆數           |

  Rule: 後置（回應）- 日誌應支援依類型篩選
    Example: 用戶僅查看部署日誌
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 開始部署
      And 事件：網站 "My Blog" 部署步驟 1 完成
      And 事件：網站 "My Blog" 部署步驟 2 完成
      When 用戶 "Alice" 查詢網站 "My Blog" 的日誌，類型為 "deployment"
      Then 操作成功
      And 查詢結果應包含：
        | field | description  |
        | logs  | 部署日誌項目 |
      And 每筆日誌項目應包含：
        | field     | description                |
        | step      | 部署步驟編號               |
        | status    | completed、failed 或 running |
        | message   | 步驟描述                   |
        | timestamp | 發生時間                   |

    Example: 用戶僅查看運行日誌
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      When 用戶 "Alice" 查詢網站 "My Blog" 的日誌，類型為 "runtime"
      Then 操作成功
      And 查詢結果應包含：
        | field | description          |
        | logs  | 來自 pods 的運行日誌 |

  Rule: 後置（回應）- 日誌應支援分頁
    Example: 用戶以分頁方式取得日誌
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      When 用戶 "Alice" 查詢網站 "My Blog" 的日誌，limit 50 且 offset 0
      Then 操作成功
      And 查詢結果應包含：
        | field  | description    |
        | logs   | 最多 50 筆日誌 |
        | total  | 可用日誌總數   |
        | limit  | 50             |
        | offset | 0              |
