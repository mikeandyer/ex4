@ignore
Feature: 永久刪除網站
  作為用戶
  我想要永久刪除我的網站
  以便移除所有託管資源

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法刪除網站
      Given 用戶 "Alice" 建立網站 "My Blog"
      When 未認證用戶永久刪除網站 "My Blog"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 用戶必須為網站擁有者
    Example: 無法刪除非自己擁有的網站
      Given 用戶 "Bob" 認證成功
      And 用戶 "Bob" 建立網站 "Bob's Store"
      When 用戶 "Alice" 永久刪除網站 "Bob's Store"
      Then 操作失敗
      And 錯誤訊息應為 "forbidden"

  Rule: 前置（狀態）- 網站必須存在
    Example: 無法刪除不存在的網站
      When 用戶 "Alice" 永久刪除 id 為 "non-existent-id" 的網站
      Then 操作失敗
      And 錯誤訊息應為 "not found"

  Rule: 前置（參數）- 網站 ID 為必填
    Example: 未提供 ID 無法刪除網站
      When 用戶 "Alice" 永久刪除網站但未提供 id
      Then 操作失敗
      And 錯誤訊息應為 "websiteId is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 網站及所有託管資源應被移除
    Example: 用戶永久刪除已啟用的網站
      Given 用戶 "Alice" 建立網站 "My Blog"
      And 事件：網站 "My Blog" 部署完成
      When 用戶 "Alice" 永久刪除網站 "My Blog"
      Then 操作成功
      And 網站 "My Blog" 應不存在
      And "My Blog" 的所有託管資源應被移除
      And WebsitePermanentlyDeleted 事件應被觸發並包含：
        | field     | description        |
        | websiteId | My Blog 的 id      |
        | userId    | Alice 的用戶 id    |
        | deletedAt | 刪除時間戳         |

    Example: 用戶永久刪除部署中的網站
      Given 用戶 "Alice" 建立網站 "My Store"
      And 事件：網站 "My Store" 開始部署
      When 用戶 "Alice" 永久刪除網站 "My Store"
      Then 操作成功
      And 網站 "My Store" 應不存在
      And 進行中的部署應被取消
      And "My Store" 的所有託管資源應被移除
