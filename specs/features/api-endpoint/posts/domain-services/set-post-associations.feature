Feature: SetPostAssociations

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
    And 系統中有以下分類：
      | id     | name | slug |
      | CAT-01 | 技術 | tech |
    And 系統中有以下標籤：
      | id     | name   | slug   |
      | TAG-01 | NextJS | nextjs |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統為文章 "POST-NONEXISTENT" 設定關聯，categories ["CAT-01"]
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（參數）- categories 提供時每個 ID 必須對應已存在的分類

    Example: 無效的 category ID 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統為文章 "POST-001" 設定關聯，categories ["INVALID-CAT"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid term id"

  Rule: 前置（參數）- tags 提供時每個 ID 必須對應已存在的標籤

    Example: 無效的 tag ID 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統為文章 "POST-001" 設定關聯，tags ["INVALID-TAG"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid term id"

  Rule: 前置（參數）- featured_media 提供時必須為有效的 attachment ID

    Example: 無效的 featured_media ID 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統為文章 "POST-001" 設定關聯，featured_media "INVALID-MEDIA"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 指定 categories 時文章應與所有指定分類建立關聯

    Example: 設定 categories 關聯成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統為文章 "POST-001" 設定關聯，categories ["CAT-01"]
      Then 操作成功
      And 文章 "POST-001" 的 categories 應包含 "CAT-01"

  Rule: 後置（狀態）- 指定 tags 時文章應與所有指定標籤建立關聯

    Example: 設定 tags 關聯成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統為文章 "POST-001" 設定關聯，tags ["TAG-01"]
      Then 操作成功
      And 文章 "POST-001" 的 tags 應包含 "TAG-01"

  Rule: 後置（狀態）- 未指定 categories 時文章不應有任何分類關聯

    Example: 未指定 categories 時無分類關聯
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統為文章 "POST-001" 設定關聯，categories 未指定
      Then 操作成功
      And 文章 "POST-001" 的 categories 應為空

  Rule: 後置（狀態）- 指定 featured_media 時文章應設定特色圖片

    Example: 設定 featured_media 成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有附件 "ATTACH-001"
      When 系統為文章 "POST-001" 設定關聯，featured_media "ATTACH-001"
      Then 操作成功
      And 文章 "POST-001" 的 featured_media 應為 "ATTACH-001"

  Rule: 後置（狀態）- 未指定 featured_media 時應為 0

    Example: 未指定 featured_media 時為 0
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統為文章 "POST-001" 設定關聯，featured_media 未指定
      Then 操作成功
      And 文章 "POST-001" 的 featured_media 應為 0

  Rule: 後置（狀態）- 指定 meta 時文章應設定對應的自訂中繼資料

    Example: 設定 meta 成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統為文章 "POST-001" 設定關聯，meta {"custom_key": "custom_value"}
      Then 操作成功
      And 文章 "POST-001" 的 meta 應包含 "custom_key" 為 "custom_value"
