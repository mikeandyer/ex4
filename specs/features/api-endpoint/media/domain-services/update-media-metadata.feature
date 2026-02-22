Feature: UpdateMediaMetadata

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 媒體必須存在

    Example: 媒體不存在時操作失敗
      When 系統更新媒體 "MEDIA-NONEXISTENT" 的中繼資料，altText "New alt"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  Rule: 前置（參數）- altText 或 meta 至少需提供其一

    Example: 未提供 altText 與 meta 時操作失敗
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統更新媒體 "MEDIA-001" 的中繼資料，未提供任何欄位
      Then 操作失敗
      And 錯誤訊息應為 "no metadata to update"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- altText 若提供應更新對應的中繼資料記錄

    Example: 更新 altText 中繼資料成功
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，altText "Old alt"
      When 系統更新媒體 "MEDIA-001" 的中繼資料，altText "Updated alt text"
      Then 操作成功
      And Media "MEDIA-001" 的 alt_text 應為 "Updated alt text"

  Rule: 後置（狀態）- meta 若提供應更新對應的自訂中繼資料記錄

    Example: 更新自訂中繼資料成功
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統更新媒體 "MEDIA-001" 的中繼資料，meta key "custom_field" value "custom_value"
      Then 操作成功
      And Media "MEDIA-001" 的 meta "custom_field" 應為 "custom_value"
