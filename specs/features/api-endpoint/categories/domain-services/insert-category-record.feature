Feature: InsertCategoryRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- name 為必要寫入欄位

    Example: 未提供 name 時無法建立分類記錄
      When 系統建立分類記錄，name 為空
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- taxonomy 固定為 category

    Example: 分類記錄的 taxonomy 為 category
      When 系統建立分類記錄，name "Technology"
      Then 操作成功
      And 分類 "CAT-001" 的 taxonomy 應為 "category"

  Rule: 後置（狀態）- description 未指定時預設為空字串

    Example: 未指定 description 時預設為空
      When 系統建立分類記錄，name "Technology"
      Then 操作成功
      And 分類 "CAT-001" 的 description 應為 ""

  Rule: 後置（狀態）- parent 未指定時預設為 0

    Example: 未指定 parent 時為頂層分類
      When 系統建立分類記錄，name "Technology"
      Then 操作成功
      And 分類 "CAT-001" 的 parent 應為 0

  Rule: 後置（狀態）- count 初始為 0

    Example: 新建分類的 count 為 0
      When 系統建立分類記錄，name "Technology"
      Then 操作成功
      And 分類 "CAT-001" 的 count 應為 0

  Rule: 後置（狀態）- 指定 parent 時分類應建立為該父分類的子分類

    Example: 建立子分類
      Given 系統中有分類 "CAT-PARENT"，name "Parent Category"
      When 系統建立分類記錄，name "Child Category"，parent "CAT-PARENT"
      Then 操作成功
      And 分類 "CAT-001" 的 parent 應為 "CAT-PARENT"

  Rule: 後置（狀態）- 支援多層巢狀子分類建立

    Example: 建立多層巢狀子分類
      Given 系統中有分類 "CAT-LEVEL1"，name "Level 1"
      And 系統中有分類 "CAT-LEVEL2"，name "Level 2"，parent "CAT-LEVEL1"
      When 系統建立分類記錄，name "Level 3"，parent "CAT-LEVEL2"
      Then 操作成功
      And 分類 "CAT-001" 的 parent 應為 "CAT-LEVEL2"

  Rule: 後置（狀態）- 指定 meta 時分類應設定對應的自訂中繼資料

    Example: 設定自訂中繼資料
      When 系統建立分類記錄，name "Technology"，meta：
        | key        | value     |
        | custom_key | custom_value |
      Then 操作成功
      And 分類 "CAT-001" 的 meta "custom_key" 應為 "custom_value"
