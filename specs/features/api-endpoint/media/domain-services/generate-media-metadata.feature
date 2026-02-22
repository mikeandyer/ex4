Feature: GenerateMediaMetadata

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 媒體記錄必須已存在

    Example: 媒體不存在時操作失敗
      When 系統為媒體 "MEDIA-NONEXISTENT" 產生中繼資料，file "photo.jpg"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  Rule: 前置（參數）- file 須為有效的媒體檔案

    Example: 無效的檔案時操作失敗
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，mimeType "image/jpeg"
      When 系統為媒體 "MEDIA-001" 產生中繼資料，file 未提供
      Then 操作失敗
      And 錯誤訊息應為 "file is required"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 圖片媒體的 mediaDetails 包含 width、height、file、filesize、sizes

    Example: JPEG 圖片產生完整中繼資料
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，mimeType "image/jpeg"
      When 系統為媒體 "MEDIA-001" 產生中繼資料，file "photo.jpg"
      Then 操作成功
      And Media "MEDIA-001" 的 media_details.width 不為空
      And Media "MEDIA-001" 的 media_details.height 不為空
      And Media "MEDIA-001" 的 media_details.filesize 不為空
      And Media "MEDIA-001" 的 media_details.sizes 應包含 "thumbnail"
      And Media "MEDIA-001" 的 media_details.sizes 應包含 "medium"
      And Media "MEDIA-001" 的 media_details.sizes 應包含 "full"

  Rule: 後置（狀態）- 圖片子尺寸包含 file、width、height、mimeType、sourceUrl

    Example: thumbnail 子尺寸包含完整資訊
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，mimeType "image/jpeg"
      When 系統為媒體 "MEDIA-001" 產生中繼資料，file "photo.jpg"
      Then 操作成功
      And Media "MEDIA-001" 的 media_details.sizes.thumbnail.width 不為空
      And Media "MEDIA-001" 的 media_details.sizes.thumbnail.height 不為空
      And Media "MEDIA-001" 的 media_details.sizes.thumbnail.source_url 不為空

  Rule: 後置（狀態）- 影片或音訊媒體的 mediaDetails 包含 filesize

    Example: MP4 影片產生 filesize 中繼資料
      Given 系統中有媒體 "MEDIA-002"，file "video.mp4"，作者 "Alice"，mimeType "video/mp4"
      When 系統為媒體 "MEDIA-002" 產生中繼資料，file "video.mp4"
      Then 操作成功
      And Media "MEDIA-002" 的 media_details.filesize 不為空

  Rule: 後置（狀態）- mediaType 根據 MIME 類型自動設定

    Example: image/jpeg 的 mediaType 為 image
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，mimeType "image/jpeg"
      When 系統為媒體 "MEDIA-001" 產生中繼資料，file "photo.jpg"
      Then 操作成功
      And Media "MEDIA-001" 的 media_type 應為 "image"

    Example: video/mp4 的 mediaType 為 video
      Given 系統中有媒體 "MEDIA-002"，file "video.mp4"，作者 "Alice"，mimeType "video/mp4"
      When 系統為媒體 "MEDIA-002" 產生中繼資料，file "video.mp4"
      Then 操作成功
      And Media "MEDIA-002" 的 media_type 應為 "video"
