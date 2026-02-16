Feature: 檢查是否可建立網站
  作為用戶
  我想要知道是否可以建立新網站
  以便前端顯示正確的流程（試用或付費）

  Background:
    Given 用戶 "Alice" 認證成功

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 用戶必須已認證

    Example: 未認證用戶無法檢查
      When 未認證用戶檢查是否可建立網站
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  # ========== 後置條件 ==========

  Rule: 後置（回應）- 有剩餘試用名額的用戶不需付費

    Example: 新用戶有 1 個試用名額
      Given 用戶 "Alice" 的試用狀態為：
        | trial_sites_allowed | trial_sites_used |
        | 1                   | 0                |
      When 用戶 "Alice" 檢查是否可建立網站
      Then 操作成功
      And 查詢結果應包含：
        | can_create | requires_payment | trial_sites_remaining |
        | true       | false            | 1                     |

  Rule: 後置（回應）- 無試用名額的用戶需要付費

    Example: 已用完所有試用名額的用戶
      Given 用戶 "Alice" 的試用狀態為：
        | trial_sites_allowed | trial_sites_used |
        | 1                   | 1                |
      When 用戶 "Alice" 檢查是否可建立網站
      Then 操作成功
      And 查詢結果應包含：
        | can_create | requires_payment | trial_sites_remaining | price_per_month |
        | true       | true             | 0                     | 1500            |
