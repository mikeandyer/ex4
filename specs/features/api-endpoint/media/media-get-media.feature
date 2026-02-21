Feature: 取得媒體
  作為用戶
  我想要透過 ID 取得單一媒體
  以便查看媒體詳細資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/media/#retrieve-a-media-item

  # ==========================================================
  # 基本查詢
  # ==========================================================

  Rule: 後置（查詢）- 可透過 ID 取得公開媒體

    Example: 任何人可查看公開媒體（無需認證）
      Given 系統中有以下媒體：
        | id      | author | title       | media_type | mime_type  | status  | alt_text       |
        | MED-001 | Alice  | Sunset Photo| image      | image/jpeg | inherit | A sunset view  |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Sunset Photo"
      And 查詢結果應包含欄位 "type" 為 "attachment"
      And 查詢結果應包含欄位 "media_type" 為 "image"
      And 查詢結果應包含欄位 "mime_type" 為 "image/jpeg"
      And 查詢結果應包含欄位 "alt_text" 為 "A sunset view"
      And 查詢結果應包含欄位 "source_url" 不為空
      And 查詢結果應包含欄位 "link" 不為空
      And 查詢結果應包含欄位 "guid" 不為空

    Example: 已認證用戶可查看公開媒體
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下媒體：
        | id      | author | title       | media_type | mime_type  | status  |
        | MED-001 | Alice  | Sunset Photo| image      | image/jpeg | inherit |
      When 用戶 "Bob" 查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "title" rendered 為 "Sunset Photo"

  Rule: 前置（存在性）- 媒體不存在回傳 404

    Example: 查詢不存在的媒體
      When 未認證用戶查詢媒體 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  # ==========================================================
  # media_details 回應
  # ==========================================================

  Rule: 後置（media_details）- 圖片回應包含尺寸資訊

    Example: 圖片媒體回應包含 media_details
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "media_details"
      And 查詢結果的 media_details 應包含 "width"
      And 查詢結果的 media_details 應包含 "height"
      And 查詢結果的 media_details 應包含 "file"
      And 查詢結果的 media_details 應包含 "sizes"

    Example: 圖片 media_details 包含多種尺寸
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果的 media_details 的 sizes 應包含 "thumbnail"
      And 查詢結果的 media_details 的 sizes 應包含 "medium"
      And 查詢結果的 media_details 的 sizes 應包含 "full"

    Example: 影片媒體回應包含 media_details
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type | status  |
        | MED-001 | Alice  | Video   | video      | video/mp4 | inherit |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "media_details"
      And 查詢結果的 media_details 應包含 "filesize"

  # ==========================================================
  # Context 回應控制
  # ==========================================================

  Rule: 後置（context）- view context 回傳 rendered 欄位

    Example: view context 不包含 raw 欄位
      Given 系統中有以下媒體：
        | id      | author | title   | caption       | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | A nice photo  | image      | image/jpeg | inherit |
      When 未認證用戶查詢媒體 "MED-001"，context 為 "view"
      Then 操作成功
      And 查詢結果的 title 應包含 rendered 欄位
      And 查詢結果的 title 不應包含 raw 欄位
      And 查詢結果的 caption 應包含 rendered 欄位
      And 查詢結果的 caption 不應包含 raw 欄位

  Rule: 後置（context）- edit context 回傳所有欄位含 raw

    Example: edit context 包含 raw 欄位
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title   | caption       | description       | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | A nice photo  | Detailed desc     | image      | image/jpeg | inherit |
      When 用戶 "Alice" 查詢媒體 "MED-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 title 應包含 raw 欄位
      And 查詢結果的 caption 應包含 raw 欄位
      And 查詢結果的 description 應包含 raw 欄位

  Rule: 前置（context）- edit context 需認證且有編輯權限

    Example: 未認證用戶無法使用 edit context
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 未認證用戶查詢媒體 "MED-001"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: 非上傳者的 Author 無法使用 edit context 查看他人媒體
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Bob" 查詢媒體 "MED-001"，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Editor 可使用 edit context 查看他人媒體
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Charlie" 查詢媒體 "MED-001"，context 為 "edit"
      Then 操作成功
      And 查詢結果的 title 應包含 raw 欄位

  Rule: 後置（context）- embed context 回傳精簡欄位

    Example: embed context 僅包含必要欄位
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 未認證用戶查詢媒體 "MED-001"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "type"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "title"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "alt_text"
      And 查詢結果應包含欄位 "caption"
      And 查詢結果應包含欄位 "media_type"
      And 查詢結果應包含欄位 "mime_type"
      And 查詢結果應包含欄位 "media_details"
      And 查詢結果應包含欄位 "source_url"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "comment_status"

  # ==========================================================
  # 附加文章資訊
  # ==========================================================

  Rule: 後置（附加）- 回應中包含附加文章 ID

    Example: 已附加到文章的媒體回傳 post ID
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  | post     |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit | POST-001 |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "post" 為 "POST-001"

    Example: 未附加到文章的媒體 post 為 0
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "post" 為 0

  # ==========================================================
  # Trash 媒體權限
  # ==========================================================

  Rule: 前置（權限）- Trash 媒體僅上傳者或 Editor+ 可查看

    Example: 上傳者可查看自己的 trash 媒體
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title         | media_type | mime_type  | status |
        | MED-001 | Alice  | Trashed Photo | image      | image/jpeg | trash  |
      When 用戶 "Alice" 查詢媒體 "MED-001"
      Then 操作成功

    Example: Editor 可查看他人的 trash 媒體
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下媒體：
        | id      | author | title         | media_type | mime_type  | status |
        | MED-001 | Alice  | Trashed Photo | image      | image/jpeg | trash  |
      When 用戶 "Charlie" 查詢媒體 "MED-001"
      Then 操作成功

    Example: 其他 Author 無法查看他人的 trash 媒體
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title         | media_type | mime_type  | status |
        | MED-001 | Alice  | Trashed Photo | image      | image/jpeg | trash  |
      When 用戶 "Bob" 查詢媒體 "MED-001"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

    Example: 未認證用戶無法查看 trash 媒體
      Given 系統中有以下媒體：
        | id      | author | title         | media_type | mime_type  | status |
        | MED-001 | Alice  | Trashed Photo | image      | image/jpeg | trash  |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  # ==========================================================
  # 各種媒體類型回應
  # ==========================================================

  Rule: 後置（媒體類型）- 不同媒體類型正確回傳

    Example: 影片媒體正確回傳類型
      Given 系統中有以下媒體：
        | id      | author | title    | media_type | mime_type | status  |
        | MED-001 | Alice  | My Video | video      | video/mp4 | inherit |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "media_type" 為 "video"
      And 查詢結果應包含欄位 "mime_type" 為 "video/mp4"

    Example: 音訊媒體正確回傳類型
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | My Song | audio      | audio/mpeg | inherit |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "media_type" 為 "audio"
      And 查詢結果應包含欄位 "mime_type" 為 "audio/mpeg"

    Example: PDF 文件正確回傳類型
      Given 系統中有以下媒體：
        | id      | author | title      | media_type  | mime_type       | status  |
        | MED-001 | Alice  | My Document| application | application/pdf | inherit |
      When 未認證用戶查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "media_type" 為 "application"
      And 查詢結果應包含欄位 "mime_type" 為 "application/pdf"
