Feature: 上傳媒體
  作為作者以上角色的用戶
  我想要上傳媒體檔案
  以便在文章中使用圖片、影片等媒體

  # 參考: https://developer.wordpress.org/rest-api/reference/media/#create-a-media-item

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與角色
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法上傳媒體
      When 未認證用戶上傳媒體，檔案為 "photo.jpg"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 upload_files 能力（Author+）

    Example: Subscriber 無法上傳媒體
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      When 用戶 "Bob" 上傳媒體，檔案為 "photo.jpg"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法上傳媒體
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      When 用戶 "Dave" 上傳媒體，檔案為 "photo.jpg"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 可上傳媒體
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"
      Then 操作成功
      And 媒體的 author 應為用戶 "Alice" 的 ID

    Example: Editor 可上傳媒體
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 上傳媒體，檔案為 "photo.jpg"
      Then 操作成功

    Example: Administrator 可上傳媒體
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      When 用戶 "Admin" 上傳媒體，檔案為 "photo.jpg"
      Then 操作成功

  # ==========================================================
  # 檔案上傳
  # ==========================================================

  Rule: 前置（參數）- 必須提供檔案

    Example: 未提供檔案無法上傳媒體
      When 用戶 "Alice" 上傳媒體但未提供檔案
      Then 操作失敗
      And 錯誤訊息應為 "file is required"

  # ==========================================================
  # 圖片上傳
  # ==========================================================

  Rule: 後置（圖片）- 上傳圖片自動生成尺寸資訊

    Example: 上傳 JPEG 圖片
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，MIME 類型為 "image/jpeg"
      Then 操作成功
      And 媒體的 media_type 應為 "image"
      And 媒體的 mime_type 應為 "image/jpeg"
      And 媒體的 type 應為 "attachment"
      And 媒體的 source_url 不為空
      And 媒體的 media_details 應包含 "width"
      And 媒體的 media_details 應包含 "height"
      And 媒體的 media_details 應包含 "sizes"

    Example: 上傳 PNG 圖片
      When 用戶 "Alice" 上傳媒體，檔案為 "screenshot.png"，MIME 類型為 "image/png"
      Then 操作成功
      And 媒體的 media_type 應為 "image"
      And 媒體的 mime_type 應為 "image/png"

    Example: 上傳 GIF 圖片
      When 用戶 "Alice" 上傳媒體，檔案為 "animation.gif"，MIME 類型為 "image/gif"
      Then 操作成功
      And 媒體的 media_type 應為 "image"
      And 媒體的 mime_type 應為 "image/gif"

    Example: 上傳 WebP 圖片
      When 用戶 "Alice" 上傳媒體，檔案為 "modern.webp"，MIME 類型為 "image/webp"
      Then 操作成功
      And 媒體的 media_type 應為 "image"
      And 媒體的 mime_type 應為 "image/webp"

  # ==========================================================
  # 影片上傳
  # ==========================================================

  Rule: 後置（影片）- 可上傳影片檔案

    Example: 上傳 MP4 影片
      When 用戶 "Alice" 上傳媒體，檔案為 "video.mp4"，MIME 類型為 "video/mp4"
      Then 操作成功
      And 媒體的 media_type 應為 "video"
      And 媒體的 mime_type 應為 "video/mp4"

  # ==========================================================
  # 音訊上傳
  # ==========================================================

  Rule: 後置（音訊）- 可上傳音訊檔案

    Example: 上傳 MP3 音訊
      When 用戶 "Alice" 上傳媒體，檔案為 "song.mp3"，MIME 類型為 "audio/mpeg"
      Then 操作成功
      And 媒體的 media_type 應為 "audio"
      And 媒體的 mime_type 應為 "audio/mpeg"

  # ==========================================================
  # 文件上傳
  # ==========================================================

  Rule: 後置（文件）- 可上傳文件檔案

    Example: 上傳 PDF 文件
      When 用戶 "Alice" 上傳媒體，檔案為 "document.pdf"，MIME 類型為 "application/pdf"
      Then 操作成功
      And 媒體的 media_type 應為 "application"
      And 媒體的 mime_type 應為 "application/pdf"

  # ==========================================================
  # 不允許的檔案類型
  # ==========================================================

  Rule: 前置（檔案類型）- 不允許的 MIME 類型無法上傳

    Example: 無法上傳可執行檔
      When 用戶 "Alice" 上傳媒體，檔案為 "malware.exe"，MIME 類型為 "application/x-msdownload"
      Then 操作失敗
      And 錯誤訊息應為 "file type not allowed"

    Example: 無法上傳 PHP 檔案
      When 用戶 "Alice" 上傳媒體，檔案為 "script.php"，MIME 類型為 "application/x-httpd-php"
      Then 操作失敗
      And 錯誤訊息應為 "file type not allowed"

  # ==========================================================
  # 檔案大小限制
  # ==========================================================

  Rule: 前置（檔案大小）- 超過大小限制無法上傳

    Example: 超過上傳大小限制
      When 用戶 "Alice" 上傳媒體，檔案大小超過系統限制
      Then 操作失敗
      And 錯誤訊息應為 "file size exceeds the limit"

  # ==========================================================
  # 標題與描述
  # ==========================================================

  Rule: 後置（metadata）- 可設定標題、替代文字、說明文字、描述

    Example: 上傳媒體並設定標題
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，標題為 "Sunset Photo"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Sunset Photo"

    Example: 上傳媒體並設定 alt_text
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，alt_text 為 "A beautiful sunset"
      Then 操作成功
      And 媒體的 alt_text 應為 "A beautiful sunset"

    Example: 上傳媒體並設定 caption
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，caption 為 "Taken at the beach"
      Then 操作成功
      And 媒體的 caption 的 raw 應為 "Taken at the beach"

    Example: 上傳媒體並設定 description
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，description 為 "A detailed description of the photo"
      Then 操作成功
      And 媒體的 description 的 raw 應為 "A detailed description of the photo"

  # ==========================================================
  # 附加到文章 (post)
  # ==========================================================

  Rule: 後置（附加）- 可將媒體附加到文章

    Example: 上傳媒體並附加到文章
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，附加到文章 "POST-001"
      Then 操作成功
      And 媒體的 post 應為 "POST-001"

    Example: 附加到不存在的文章應失敗
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，附加到文章 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # Slug 自動生成
  # ==========================================================

  Rule: 後置（slug）- 自動生成 slug

    Example: 上傳媒體時自動產生 slug
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"
      Then 操作成功
      And 媒體的 slug 不為空

    Example: slug 重複時自動加數字後綴
      Given 系統中已有媒體，slug 為 "photo"
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"
      Then 操作成功
      And 媒體的 slug 應為 "photo-2"

  # ==========================================================
  # 指定作者 (Editor+ only)
  # ==========================================================

  Rule: 前置（角色限制）- 只有 Editor 以上可指定他人為上傳者

    Example: Editor 可指定他人為上傳者
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      When 用戶 "Charlie" 上傳媒體，檔案為 "photo.jpg"，author 為用戶 "Alice" 的 ID
      Then 操作成功
      And 媒體的 author 應為用戶 "Alice" 的 ID

    Example: Author 無法指定他人為上傳者
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，author 為用戶 "Bob" 的 ID
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # 完整欄位
  # ==========================================================

  Rule: 後置（完整欄位）- 可上傳包含所有欄位的媒體

    Example: 上傳包含完整欄位的媒體
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      When 用戶 "Alice" 上傳媒體：
        | file      | title        | alt_text           | caption            | description                | post     |
        | photo.jpg | Sunset Photo | A beautiful sunset | Taken at the beach | Detailed photo description | POST-001 |
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Sunset Photo"
      And 媒體的 alt_text 應為 "A beautiful sunset"
      And 媒體的 post 應為 "POST-001"
      And 媒體的 media_type 應為 "image"
      And 媒體的 source_url 不為空

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可設定自訂中繼資料

    Example: 上傳媒體並設定 meta
      When 用戶 "Alice" 上傳媒體，檔案為 "photo.jpg"，meta 為 {"copyright": "2026 Alice"}
      Then 操作成功
      And 媒體的 meta 應包含 "copyright" 為 "2026 Alice"
