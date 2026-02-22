Feature: GenerateCategoryUniqueSlug

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 分類必須存在

    Example: 分類不存在時操作失敗
      When 系統為分類 "CAT-NONEXISTENT" 生成唯一 slug，name "Technology"
      Then 操作失敗

  Rule: 前置（參數）- name 為生成 slug 的必要來源

    Example: 未提供 name 且未提供 slug 時操作失敗
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統為分類 "CAT-001" 生成唯一 slug，name 為空
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 未提供 slug 時系統應從 name 自動生成 slug

    Example: 從 name 自動生成 slug
      Given 系統中有分類 "CAT-001"，name "Web Development"
      When 系統為分類 "CAT-001" 生成唯一 slug，name "Web Development"
      Then 操作成功
      And 分類 "CAT-001" 的 slug 應為 "web-development"

  Rule: 後置（狀態）- 提供自訂 slug 時分類的 slug 應為指定值

    Example: 自訂 slug 應正確寫入
      Given 系統中有分類 "CAT-001"，name "Technology"
      When 系統為分類 "CAT-001" 生成唯一 slug，name "Technology"，slug "tech"
      Then 操作成功
      And 分類 "CAT-001" 的 slug 應為 "tech"

  Rule: 後置（狀態）- 自動生成的 slug 與現有分類碰撞時應加上 -2 後綴

    Example: slug 碰撞時自動加 -2 後綴
      Given 系統中有分類 "CAT-EXISTING"，slug "technology"
      And 系統中有分類 "CAT-001"，name "Technology"
      When 系統為分類 "CAT-001" 生成唯一 slug，name "Technology"
      Then 操作成功
      And 分類 "CAT-001" 的 slug 應為 "technology-2"

  Rule: 後置（狀態）- 自訂 slug 與現有分類碰撞時應加上 -2 後綴

    Example: 自訂 slug 碰撞時自動加 -2 後綴
      Given 系統中有分類 "CAT-EXISTING"，slug "tech"
      And 系統中有分類 "CAT-001"，name "Technology"
      When 系統為分類 "CAT-001" 生成唯一 slug，name "Technology"，slug "tech"
      Then 操作成功
      And 分類 "CAT-001" 的 slug 應為 "tech-2"
