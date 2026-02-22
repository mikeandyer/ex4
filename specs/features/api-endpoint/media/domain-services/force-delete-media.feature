Feature: ForceDeleteMedia

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 媒體必須存在

    Example: 媒體不存在時操作失敗
      When 系統對 Media "MEDIA-NONEXISTENT" 永久刪除
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  Rule: 前置（參數）- mediaId 須為有效的媒體 ID

    Example: 無效的 mediaId 操作失敗
      When 系統對 Media "MEDIA-INVALID" 永久刪除
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 媒體記錄從資料庫中永久刪除

    Example: 刪除後以相同 ID 查詢視為資源不存在
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統對 Media "MEDIA-001" 永久刪除
      Then 操作成功
      And Media "MEDIA-001" 應不存在

  Rule: 後置（狀態）- 媒體的所有中繼資料一併移除

    Example: 刪除後中繼資料一併清除
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，altText "Photo alt"
      When 系統對 Media "MEDIA-001" 永久刪除
      Then 操作成功
      And Media "MEDIA-001" 的中繼資料應不存在

  Rule: 後置（狀態）- 磁碟上的實體檔案一併刪除

    Example: 刪除後原檔與所有子尺寸一併刪除
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，mimeType "image/jpeg"
      When 系統對 Media "MEDIA-001" 永久刪除
      Then 操作成功
      And Media "MEDIA-001" 的實體檔案應不存在

  Rule: 後置（狀態）- 父文章若有附加不受影響

    Example: 刪除媒體不影響附加的父文章
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"，post "POST-001"
      When 系統對 Media "MEDIA-001" 永久刪除
      Then 操作成功
      And Media "MEDIA-001" 應不存在
      And 文章 "POST-001" 應存在
