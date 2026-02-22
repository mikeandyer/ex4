Feature: UpdatePostAssociations

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
    And 系統中有以下分類：
      | id     | name | slug |
      | CAT-01 | 技術 | tech |
      | CAT-02 | 生活 | life |
    And 系統中有以下標籤：
      | id     | name   | slug   |
      | TAG-01 | NextJS | nextjs |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統更新文章 "POST-NONEXISTENT" 的關聯，format "gallery"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 若提供 format，文章格式應更新為指定值

    Example: 更新 format 成功
      Given 系統中有文章 "POST-001"，作者 "Alice"，format "standard"
      When 系統更新文章 "POST-001" 的關聯，format "gallery"
      Then 操作成功
      And 文章 "POST-001" 的 format 應為 "gallery"

  Rule: 後置（狀態）- 若提供 featured_media，特色圖片應更新為指定的 attachment ID

    Example: 更新 featured_media 成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有附件 "ATTACH-001"
      When 系統更新文章 "POST-001" 的關聯，featured_media "ATTACH-001"
      Then 操作成功
      And 文章 "POST-001" 的 featured_media 應為 "ATTACH-001"

  Rule: 後置（狀態）- 若提供 featured_media 為 0，應移除特色圖片

    Example: 移除 featured_media 成功
      Given 系統中有文章 "POST-001"，作者 "Alice"，featured_media "ATTACH-001"
      When 系統更新文章 "POST-001" 的關聯，featured_media 0
      Then 操作成功
      And 文章 "POST-001" 的 featured_media 應為 0

  Rule: 後置（狀態）- 若提供 categories，新陣列取代舊的分類關聯

    Example: 更新 categories 取代語義
      Given 系統中有文章 "POST-001"，作者 "Alice"，categories ["CAT-01"]
      When 系統更新文章 "POST-001" 的關聯，categories ["CAT-02"]
      Then 操作成功
      And 文章 "POST-001" 的 categories 應包含 "CAT-02"
      And 文章 "POST-001" 的 categories 不應包含 "CAT-01"

  Rule: 後置（狀態）- 若提供空陣列 categories，應移除所有分類關聯

    Example: 移除所有分類
      Given 系統中有文章 "POST-001"，作者 "Alice"，categories ["CAT-01"]
      When 系統更新文章 "POST-001" 的關聯，categories []
      Then 操作成功
      And 文章 "POST-001" 的 categories 應為空

  Rule: 後置（狀態）- 若提供 sticky，置頂狀態應更新為指定值

    Example: 更新 sticky 成功
      Given 系統中有文章 "POST-001"，作者 "Alice"，sticky false
      When 系統更新文章 "POST-001" 的關聯，sticky true
      Then 操作成功
      And 文章 "POST-001" 的 sticky 應為 true
