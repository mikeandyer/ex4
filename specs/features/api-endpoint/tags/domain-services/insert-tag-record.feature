Feature: InsertTagRecord

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- name 為必要的建立欄位

    Example: 提供 name 建立標籤
      When 系統對標籤 "TAG-001" 建立記錄，name "Technology"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- taxonomy 固定為 post_tag

    Example: 新標籤的 taxonomy 為 post_tag
      When 系統對標籤 "TAG-001" 建立記錄，name "Technology"
      Then 操作成功
      And 標籤 "TAG-001" 的 taxonomy 應為 "post_tag"

  Rule: 後置（狀態）- count 初始為 0

    Example: 新標籤的 count 為 0
      When 系統對標籤 "TAG-001" 建立記錄，name "Technology"
      Then 操作成功
      And 標籤 "TAG-001" 的 count 應為 0

  Rule: 後置（狀態）- description 未指定時預設為空字串

    Example: 未提供 description 時預設為空字串
      When 系統對標籤 "TAG-001" 建立記錄，name "Technology"
      Then 操作成功
      And 標籤 "TAG-001" 的 description 應為 ""

    Example: 提供 description 時正確寫入
      When 系統對標籤 "TAG-001" 建立記錄，name "Technology"，description "Tech articles"
      Then 操作成功
      And 標籤 "TAG-001" 的 description 應為 "Tech articles"

  Rule: 後置（狀態）- 指定 meta 時標籤應設定對應的自訂中繼資料

    Example: 設定 meta 中繼資料
      When 系統對標籤 "TAG-001" 建立記錄，name "Technology"，meta_key "color"，meta_value "blue"
      Then 操作成功
      And 標籤 "TAG-001" 的 meta "color" 應為 "blue"
