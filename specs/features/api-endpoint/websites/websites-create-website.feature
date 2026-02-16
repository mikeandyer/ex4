@ignore
Feature: 建立網站
  作為用戶
  我想要建立一個新的 WordPress 網站
  以便系統開始佈建

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證
    Example: 未認證用戶無法建立網站
      When 未認證用戶建立網站 "My Blog"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- 免費方案用戶只能建立 1 個網站
    Example: 免費方案用戶無法建立第二個網站
      Given 用戶 "Alice" 為免費方案
      And 用戶 "Alice" 已建立網站 "First Site"
      When 用戶 "Alice" 建立網站 "Second Site"
      Then 操作失敗
      And 錯誤訊息應為 "free plan allows only 1 website"

  Rule: 前置（參數）- 名稱為必填
    Example: 未提供名稱無法建立網站
      When 用戶 "Alice" 建立網站但未提供名稱
      Then 操作失敗
      And 錯誤訊息應為 "name is required"

  Rule: 前置（參數）- 名稱不得超過 100 個字元
    Example: 名稱超過 100 個字元無法建立網站
      When 用戶 "Alice" 建立名稱為 101 個字元的網站
      Then 操作失敗
      And 錯誤訊息應為 "name must not exceed 100 characters"

  Rule: 前置（參數）- 描述若提供則必須為 3-100 個字
    Example: 描述太短無法建立網站
      When 用戶 "Alice" 以下列資料建立網站：
        | name        | My Site |
        | description | Hi      |
      Then 操作失敗
      And 錯誤訊息應為 "description must be at least 3 words"

    Example: 描述太長無法建立網站
      When 用戶 "Alice" 建立描述為 101 個字的網站
      Then 操作失敗
      And 錯誤訊息應為 "description must not exceed 100 words"

  Rule: 前置（參數）- 產業若提供則必須為有效值
    Example: 無效產業無法建立網站
      When 用戶 "Alice" 以下列資料建立網站：
        | name     | My Site         |
        | industry | InvalidIndustry |
      Then 操作失敗
      And 錯誤訊息應為 "industry must be a valid IndustryType"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 網站應被建立並開始部署
    Example: 用戶以基本資料建立網站
      When 用戶 "Alice" 建立網站 "My Blog"
      Then 操作成功
      And 網站 "My Blog" 應存在於用戶 "Alice" 名下
      And 網站 "My Blog" 狀態應為 "PROVISIONING"
      And 網站 "My Blog" 應有唯一子網域
      And WebsiteCreated 事件應被觸發並包含：
        | field     | description        |
        | websiteId | My Blog 的 id      |
        | userId    | Alice 的用戶 id    |
        | createdAt | 建立時間戳         |

    Example: 用戶以完整資料建立網站
      When 用戶 "Alice" 以下列資料建立網站：
        | name        | Coffee Shop Site                    |
        | description | A cozy coffee shop in downtown area |
        | industry    | Food & Beverage                     |
      Then 操作成功
      And 網站 "Coffee Shop Site" 應存在於用戶 "Alice" 名下
      And 網站 "Coffee Shop Site" 狀態應為 "PROVISIONING"
      And 網站 "Coffee Shop Site" 應有唯一子網域
      And 網站 "Coffee Shop Site" 產業應為 "Food & Beverage"
