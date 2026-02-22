Feature: GenerateUniqueTagSlug

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 標籤必須存在

    Example: 標籤不存在時操作失敗
      When 系統為標籤 "TAG-NONEXISTENT" 生成唯一 slug，name "Technology"
      Then 操作失敗
      And 錯誤訊息應為 "tag not found"

  Rule: 前置（參數）- tag_id 與 name 為必要輸入

    Example: 提供 tag_id 與 name 生成 slug
      Given 系統中有標籤 "TAG-001"，name "Technology"
      When 系統為標籤 "TAG-001" 生成唯一 slug，name "Technology"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 未提供 slug 時系統應從 name 自動生成 slug

    Example: 從 name 自動生成 slug
      Given 系統中有標籤 "TAG-001"，name "Technology Tips"
      When 系統為標籤 "TAG-001" 生成唯一 slug，name "Technology Tips"
      Then 操作成功
      And 標籤 "TAG-001" 的 slug 應為 "technology-tips"

  Rule: 後置（狀態）- 提供自訂 slug 時標籤的 slug 應為指定值

    Example: 自訂 slug 應正確寫入
      Given 系統中有標籤 "TAG-001"，name "Technology"
      When 系統為標籤 "TAG-001" 生成唯一 slug，name "Technology"，slug "my-tech"
      Then 操作成功
      And 標籤 "TAG-001" 的 slug 應為 "my-tech"

  Rule: 後置（狀態）- 自動生成的 slug 與現有標籤碰撞時應加上 -2 後綴

    Example: slug 碰撞時自動加 -2 後綴
      Given 系統中有標籤 "TAG-EXISTING"，slug "technology"
      And 系統中有標籤 "TAG-001"，name "Technology"
      When 系統為標籤 "TAG-001" 生成唯一 slug，name "Technology"
      Then 操作成功
      And 標籤 "TAG-001" 的 slug 應為 "technology-2"

  Rule: 後置（狀態）- 自訂 slug 與現有標籤碰撞時應加上 -2 後綴

    Example: 自訂 slug 碰撞時自動加 -2 後綴
      Given 系統中有標籤 "TAG-EXISTING"，slug "my-tag"
      And 系統中有標籤 "TAG-001"，name "Technology"
      When 系統為標籤 "TAG-001" 生成唯一 slug，name "Technology"，slug "my-tag"
      Then 操作成功
      And 標籤 "TAG-001" 的 slug 應為 "my-tag-2"

  Rule: 後置（狀態）- 生成的 slug 不得為空

    Example: 生成的 slug 不為空
      Given 系統中有標籤 "TAG-001"，name "Valid Tag"
      When 系統為標籤 "TAG-001" 生成唯一 slug，name "Valid Tag"
      Then 操作成功
      And 標籤 "TAG-001" 的 slug 不為空
