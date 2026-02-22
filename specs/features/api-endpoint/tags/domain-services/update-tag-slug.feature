Feature: UpdateTagSlug

  Background:
    Given 系統中有以下用戶：
      | name | role   |
      | Bob  | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 標籤必須存在

    Example: 標籤不存在時操作失敗
      When 系統更新標籤 "TAG-NONEXISTENT" 的 slug，slug "new-slug"
      Then 操作失敗
      And 錯誤訊息應為 "tag not found"

  Rule: 前置（參數）- slug 為選填參數

    Example: 提供 slug 更新標籤
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"
      When 系統更新標籤 "TAG-001" 的 slug，slug "tech"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 若提供 slug 標籤的 slug 應更新為指定值

    Example: slug 更新為指定值
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"
      When 系統更新標籤 "TAG-001" 的 slug，slug "tech"
      Then 操作成功
      And 標籤 "TAG-001" 的 slug 應為 "tech"

  Rule: 後置（狀態）- 若新 slug 與現有標籤碰撞應自動加上 -2 後綴

    Example: slug 碰撞時自動加 -2 後綴
      Given 系統中有標籤 "TAG-EXISTING"，slug "science"
      And 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"
      When 系統更新標籤 "TAG-001" 的 slug，slug "science"
      Then 操作成功
      And 標籤 "TAG-001" 的 slug 應為 "science-2"

  Rule: 後置（狀態）- 未提供 slug 時 slug 保持不變

    Example: 未提供 slug 時保持原值
      Given 系統中有標籤 "TAG-001"，name "Technology"，slug "technology"
      When 系統更新標籤 "TAG-001" 的 slug
      Then 操作成功
      And 標籤 "TAG-001" 的 slug 應為 "technology"
