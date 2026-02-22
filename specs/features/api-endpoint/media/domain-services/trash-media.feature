Feature: TrashMedia

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 媒體必須存在

    Example: 媒體不存在時操作失敗
      When 系統對 Media "MEDIA-NONEXISTENT" 移至回收桶
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  Rule: 前置（參數）- mediaId 須為有效的媒體 ID

    Example: 無效的 mediaId 操作失敗
      When 系統對 Media "MEDIA-INVALID" 移至回收桶
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 媒體狀態應變更為 trash

    Example: 移至回收桶後狀態為 trash
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統對 Media "MEDIA-001" 移至回收桶
      Then 操作成功
      And Media "MEDIA-001" 的 status 應為 "trash"

  Rule: 後置（狀態）- 實體檔案不受影響

    Example: 移至回收桶後實體檔案仍保留
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統對 Media "MEDIA-001" 移至回收桶
      Then 操作成功
      And Media "MEDIA-001" 的 source_url 不為空

  Rule: 後置（狀態）- 回收桶中的媒體仍可被上傳者或 Editor 以上查詢

    Example: 回收桶中的媒體上傳者可查詢
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，status "inherit"
      When 系統對 Media "MEDIA-001" 移至回收桶
      Then 操作成功
      And Media "MEDIA-001" 的 status 應為 "trash"
      And Media "MEDIA-001" 應可被上傳者 "Alice" 查詢
