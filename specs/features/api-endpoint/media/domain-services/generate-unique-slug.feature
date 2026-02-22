Feature: GenerateUniqueSlug

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 媒體記錄必須已存在

    Example: 媒體不存在時操作失敗
      When 系統為媒體 "MEDIA-NONEXISTENT" 生成唯一 slug，fileName "photo.jpg"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  Rule: 前置（參數）- fileName 須為有效值

    Example: fileName 為空時操作失敗
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"
      When 系統為媒體 "MEDIA-001" 生成唯一 slug，fileName ""
      Then 操作失敗
      And 錯誤訊息應為 "file name is required"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- slug 從檔案名稱自動生成

    Example: 從檔案名稱自動生成 slug
      Given 系統中有媒體 "MEDIA-001"，file "my-vacation-photo.jpg"，作者 "Alice"
      When 系統為媒體 "MEDIA-001" 生成唯一 slug，fileName "my-vacation-photo.jpg"
      Then 操作成功
      And Media "MEDIA-001" 的 slug 應為 "my-vacation-photo"

  Rule: 後置（狀態）- slug 與現有媒體碰撞時自動加上 -2 後綴

    Example: slug 碰撞時自動加 -2 後綴
      Given 系統中有媒體 "MEDIA-EXISTING"，slug "photo"
      And 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"
      When 系統為媒體 "MEDIA-001" 生成唯一 slug，fileName "photo.jpg"
      Then 操作成功
      And Media "MEDIA-001" 的 slug 應為 "photo-2"

  Rule: 後置（狀態）- 生成的 slug 不得為空

    Example: 生成的 slug 不為空
      Given 系統中有媒體 "MEDIA-001"，file "image.png"，作者 "Alice"
      When 系統為媒體 "MEDIA-001" 生成唯一 slug，fileName "image.png"
      Then 操作成功
      And Media "MEDIA-001" 的 slug 不為空
