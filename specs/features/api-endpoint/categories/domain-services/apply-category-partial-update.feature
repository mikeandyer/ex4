Feature: ApplyCategoryPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 分類必須存在

    Example: 分類不存在時操作失敗
      When 系統對分類 "CAT-NONEXISTENT" 執行部分更新，name "New Name"
      Then 操作失敗

  Rule: 前置（參數）- categoryId 為必要參數

    Example: 未指定 categoryId 時操作失敗
      When 系統對分類 "" 執行部分更新，name "New Name"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新未提供的欄位保持原值

    Example: 僅更新 name 時 description 保持不變
      Given 系統中有分類 "CAT-001"，name "Technology"，description "Tech articles"
      When 系統對分類 "CAT-001" 執行部分更新，name "Tech"
      Then 操作成功
      And 分類 "CAT-001" 的 name 應為 "Tech"
      And 分類 "CAT-001" 的 description 應為 "Tech articles"

  Rule: 後置（狀態）- 指定 name 時分類名稱應更新為指定值

    Example: 更新分類名稱
      Given 系統中有分類 "CAT-001"，name "Old Name"
      When 系統對分類 "CAT-001" 執行部分更新，name "New Name"
      Then 操作成功
      And 分類 "CAT-001" 的 name 應為 "New Name"

  Rule: 後置（狀態）- 指定 description 時分類描述應更新為指定值

    Example: 更新分類描述
      Given 系統中有分類 "CAT-001"，name "Technology"，description "Old description"
      When 系統對分類 "CAT-001" 執行部分更新，description "New description"
      Then 操作成功
      And 分類 "CAT-001" 的 description 應為 "New description"

  Rule: 後置（狀態）- 指定 slug 時分類 slug 應更新為指定值

    Example: 更新分類 slug
      Given 系統中有分類 "CAT-001"，name "Technology"，slug "technology"
      When 系統對分類 "CAT-001" 執行部分更新，slug "tech"
      Then 操作成功
      And 分類 "CAT-001" 的 slug 應為 "tech"

  Rule: 後置（狀態）- 指定 parent 為有效分類 ID 時分類應移為子分類

    Example: 將頂層分類移為子分類
      Given 系統中有分類 "CAT-PARENT"，name "Parent"
      And 系統中有分類 "CAT-001"，name "Technology"，parent 0
      When 系統對分類 "CAT-001" 執行部分更新，parent "CAT-PARENT"
      Then 操作成功
      And 分類 "CAT-001" 的 parent 應為 "CAT-PARENT"

  Rule: 後置（狀態）- 指定 parent 為 0 時分類應移為頂層分類

    Example: 將子分類移為頂層分類
      Given 系統中有分類 "CAT-PARENT"，name "Parent"
      And 系統中有分類 "CAT-001"，name "Technology"，parent "CAT-PARENT"
      When 系統對分類 "CAT-001" 執行部分更新，parent 0
      Then 操作成功
      And 分類 "CAT-001" 的 parent 應為 0

  Rule: 後置（狀態）- 指定 meta 時自訂中繼資料應更新為指定值

    Example: 更新分類中繼資料
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統對分類 "CAT-001" 執行部分更新，meta：
        | key        | value     |
        | custom_key | new_value |
      Then 操作成功
      And 分類 "CAT-001" 的 meta "custom_key" 應為 "new_value"

  Rule: 後置（狀態）- 可同時更新多個欄位

    Example: 同時更新 name 和 description
      Given 系統中有分類 "CAT-001"，name "Old Name"，description "Old description"
      When 系統對分類 "CAT-001" 執行部分更新，name "New Name"，description "New description"
      Then 操作成功
      And 分類 "CAT-001" 的 name 應為 "New Name"
      And 分類 "CAT-001" 的 description 應為 "New description"
