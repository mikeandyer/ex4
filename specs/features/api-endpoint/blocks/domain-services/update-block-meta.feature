Feature: UpdateBlockMeta

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 區塊必須存在

    Example: 區塊不存在時操作失敗
      When 系統更新區塊 "BLOCK-NONEXISTENT" 的中繼資料，meta：
        | key        | value    |
        | custom_key | custom_value |
      Then 操作失敗

  Rule: 前置（參數）- blockId 為必要參數

    Example: 未指定 blockId 時操作失敗
      When 系統更新區塊 "" 的中繼資料，meta：
        | key        | value    |
        | custom_key | custom_value |
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 指定 meta 時區塊的自訂中繼資料應更新為指定值

    Example: 更新區塊的中繼資料
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統更新區塊 "BLOCK-001" 的中繼資料，meta：
        | key          | value      |
        | custom_field | new_value  |
      Then 操作成功
      And 區塊 "BLOCK-001" 的 meta "custom_field" 應為 "new_value"
