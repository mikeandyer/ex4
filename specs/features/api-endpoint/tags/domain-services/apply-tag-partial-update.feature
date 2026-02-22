Feature: ApplyTagPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 標籤必須存在

    Example: 標籤不存在時操作失敗
      When 系統對標籤 "TAG-NONEXISTENT" 執行部分更新，name "New Name"
      Then 操作失敗
      And 錯誤訊息應為 "tag not found"

  Rule: 前置（參數）- name 若提供不得為空

    Example: name 為空字串時操作失敗
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"
      When 系統對標籤 "TAG-001" 執行部分更新，name ""
      Then 操作失敗
      And 錯誤訊息應為 "name must not be empty"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新，未提供的欄位保持原值

    Example: 僅更新 name，其餘欄位保持不變
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"
      When 系統對標籤 "TAG-001" 執行部分更新，name "Tech"
      Then 操作成功
      And 標籤 "TAG-001" 的 name 應為 "Tech"
      And 標籤 "TAG-001" 的 slug 應為 "technology"
      And 標籤 "TAG-001" 的 description 應為 "Tech articles"

  Rule: 後置（狀態）- 可同時更新多個欄位

    Example: 同時更新 name 與 description
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"，description "Tech articles"
      When 系統對標籤 "TAG-001" 執行部分更新，name "Tech"，description "Updated description"
      Then 操作成功
      And 標籤 "TAG-001" 的 name 應為 "Tech"
      And 標籤 "TAG-001" 的 description 應為 "Updated description"

  Rule: 後置（狀態）- 指定 meta 時標籤的自訂中繼資料應更新為指定值

    Example: 更新 meta 中繼資料
      Given 系統中有標籤 "TAG-001"，name "Technology"，meta_key "color"，meta_value "blue"
      When 系統對標籤 "TAG-001" 執行部分更新，meta_key "color"，meta_value "red"
      Then 操作成功
      And 標籤 "TAG-001" 的 meta "color" 應為 "red"
