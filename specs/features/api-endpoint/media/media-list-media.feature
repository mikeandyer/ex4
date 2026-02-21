Feature: 媒體列表
  作為用戶
  我想要查詢媒體列表
  以便瀏覽網站上的所有媒體

  # 參考: https://developer.wordpress.org/rest-api/reference/media/#list-media

  # ==========================================================
  # 預設行為
  # ==========================================================

  Rule: 後置（預設）- 預設返回公開可見媒體，依日期降序，每頁 10 筆

    Example: 未認證用戶查詢媒體列表，返回公開媒體
      Given 系統中有以下媒體：
        | id      | author | title       | media_type | mime_type  | status  | date                 |
        | MED-001 | Alice  | Photo 1     | image      | image/jpeg | inherit | 2026-01-01T10:00:00  |
        | MED-002 | Alice  | Photo 2     | image      | image/png  | inherit | 2026-01-02T10:00:00  |
        | MED-003 | Bob    | Document    | application| application/pdf | inherit | 2026-01-03T10:00:00  |
      When 未認證用戶查詢媒體列表
      Then 操作成功
      And 查詢結果應包含 3 筆媒體
      And 第 1 筆媒體的標題應為 "Document"
      And 第 2 筆媒體的標題應為 "Photo 2"
      And 第 3 筆媒體的標題應為 "Photo 1"

  # ==========================================================
  # 分頁 (page, per_page, offset)
  # ==========================================================

  Rule: 後置（分頁）- 支援分頁查詢

    Example: 指定每頁筆數
      Given 系統中有 15 筆已發布媒體
      When 未認證用戶查詢媒體列表，page 為 1，per_page 為 5
      Then 操作成功
      And 查詢結果應包含 5 筆媒體
      And 查詢結果的 total 應為 15
      And 查詢結果的 total_pages 應為 3

    Example: 查詢第二頁
      Given 系統中有 15 筆已發布媒體
      When 未認證用戶查詢媒體列表，page 為 2，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 5 筆媒體

    Example: 預設每頁 10 筆
      Given 系統中有 15 筆已發布媒體
      When 未認證用戶查詢媒體列表
      Then 操作成功
      And 查詢結果應包含 10 筆媒體

    Example: 使用 offset 跳過前 N 筆
      Given 系統中有 15 筆已發布媒體
      When 未認證用戶查詢媒體列表，offset 為 5，per_page 為 10
      Then 操作成功
      And 查詢結果應包含 10 筆媒體

    Example: per_page 最大值為 100
      When 未認證用戶查詢媒體列表，per_page 為 200
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  # ==========================================================
  # 依媒體類型篩選 (media_type)
  # ==========================================================

  Rule: 後置（篩選）- 支援依媒體類型篩選

    Example: 篩選圖片類型媒體
      Given 系統中有以下媒體：
        | id      | author | title     | media_type  | mime_type       | status  |
        | MED-001 | Alice  | Photo     | image       | image/jpeg      | inherit |
        | MED-002 | Alice  | Video     | video       | video/mp4       | inherit |
        | MED-003 | Alice  | Document  | application | application/pdf | inherit |
        | MED-004 | Alice  | Another   | image       | image/png       | inherit |
      When 未認證用戶查詢媒體列表，篩選 media_type 為 "image"
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

    Example: 篩選影片類型媒體
      Given 系統中有以下媒體：
        | id      | author | title     | media_type  | mime_type  | status  |
        | MED-001 | Alice  | Photo     | image       | image/jpeg | inherit |
        | MED-002 | Alice  | Video 1   | video       | video/mp4  | inherit |
        | MED-003 | Alice  | Video 2   | video       | video/webm | inherit |
      When 未認證用戶查詢媒體列表，篩選 media_type 為 "video"
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

    Example: 篩選音訊類型媒體
      Given 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo     | image      | image/jpeg | inherit |
        | MED-002 | Alice  | Song      | audio      | audio/mpeg | inherit |
      When 未認證用戶查詢媒體列表，篩選 media_type 為 "audio"
      Then 操作成功
      And 查詢結果應包含 1 筆媒體
      And 第 1 筆媒體的標題應為 "Song"

  # ==========================================================
  # 依 MIME 類型篩選 (mime_type)
  # ==========================================================

  Rule: 後置（篩選）- 支援依 MIME 類型篩選

    Example: 篩選特定 MIME 類型
      Given 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | JPEG      | image      | image/jpeg | inherit |
        | MED-002 | Alice  | PNG       | image      | image/png  | inherit |
        | MED-003 | Alice  | GIF       | image      | image/gif  | inherit |
      When 未認證用戶查詢媒體列表，篩選 mime_type 為 "image/jpeg"
      Then 操作成功
      And 查詢結果應包含 1 筆媒體
      And 第 1 筆媒體的標題應為 "JPEG"

  # ==========================================================
  # 依作者篩選 (author, author_exclude)
  # ==========================================================

  Rule: 後置（篩選）- 支援依作者篩選與排除

    Example: 依作者篩選媒體
      Given 系統中有以下媒體：
        | id      | author | title        | media_type | mime_type  | status  |
        | MED-001 | Alice  | Alice Photo  | image      | image/jpeg | inherit |
        | MED-002 | Bob    | Bob Photo    | image      | image/jpeg | inherit |
        | MED-003 | Alice  | Alice Video  | video      | video/mp4  | inherit |
      When 未認證用戶查詢媒體列表，篩選作者為 "Alice"
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

    Example: 排除指定作者
      Given 系統中有以下媒體：
        | id      | author | title        | media_type | mime_type  | status  |
        | MED-001 | Alice  | Alice Photo  | image      | image/jpeg | inherit |
        | MED-002 | Bob    | Bob Photo    | image      | image/jpeg | inherit |
        | MED-003 | Charlie| Charlie Doc  | application| application/pdf | inherit |
      When 未認證用戶查詢媒體列表，排除作者 "Alice"
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

  # ==========================================================
  # 搜尋 (search)
  # ==========================================================

  Rule: 後置（搜尋）- 支援媒體標題搜尋

    Example: 依關鍵字搜尋媒體
      Given 系統中有以下媒體：
        | id      | author | title            | media_type | mime_type  | status  |
        | MED-001 | Alice  | Sunset Photo     | image      | image/jpeg | inherit |
        | MED-002 | Alice  | Mountain Photo   | image      | image/jpeg | inherit |
        | MED-003 | Alice  | Project Document | application| application/pdf | inherit |
      When 未認證用戶查詢媒體列表，搜尋 "Photo"
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

  # ==========================================================
  # 排序 (orderby, order)
  # ==========================================================

  Rule: 後置（排序）- 支援多種排序方式

    Example: 依標題升序排列
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Charlie | image      | image/jpeg | inherit |
        | MED-002 | Alice  | Alpha   | image      | image/png  | inherit |
        | MED-003 | Alice  | Bravo   | video      | video/mp4  | inherit |
      When 未認證用戶查詢媒體列表，排序為 "title" 順序為 "asc"
      Then 操作成功
      And 第 1 筆媒體的標題應為 "Alpha"
      And 第 2 筆媒體的標題應為 "Bravo"
      And 第 3 筆媒體的標題應為 "Charlie"

    Example: 依修改時間降序排列
      Given 系統中有以下媒體：
        | id      | author | title  | media_type | mime_type  | status  | modified             |
        | MED-001 | Alice  | Old    | image      | image/jpeg | inherit | 2026-01-01T10:00:00  |
        | MED-002 | Alice  | New    | image      | image/png  | inherit | 2026-01-03T10:00:00  |
        | MED-003 | Alice  | Middle | video      | video/mp4  | inherit | 2026-01-02T10:00:00  |
      When 未認證用戶查詢媒體列表，排序為 "modified" 順序為 "desc"
      Then 操作成功
      And 第 1 筆媒體的標題應為 "New"
      And 第 2 筆媒體的標題應為 "Middle"
      And 第 3 筆媒體的標題應為 "Old"

    Example: 依 ID 排序
      Given 系統中有以下媒體：
        | id      | author | title  | media_type | mime_type  | status  |
        | MED-003 | Alice  | Third  | image      | image/jpeg | inherit |
        | MED-001 | Alice  | First  | image      | image/png  | inherit |
        | MED-002 | Alice  | Second | video      | video/mp4  | inherit |
      When 未認證用戶查詢媒體列表，排序為 "id" 順序為 "asc"
      Then 操作成功
      And 第 1 筆媒體的標題應為 "First"
      And 第 2 筆媒體的標題應為 "Second"
      And 第 3 筆媒體的標題應為 "Third"

  # ==========================================================
  # 日期範圍篩選 (after, before)
  # ==========================================================

  Rule: 後置（日期篩選）- 支援日期範圍篩選

    Example: 篩選指定日期之後上傳的媒體
      Given 系統中有以下媒體：
        | id      | author | title  | media_type | mime_type  | status  | date                 |
        | MED-001 | Alice  | Old    | image      | image/jpeg | inherit | 2026-01-01T10:00:00  |
        | MED-002 | Alice  | Mid    | image      | image/png  | inherit | 2026-01-15T10:00:00  |
        | MED-003 | Alice  | New    | image      | image/gif  | inherit | 2026-02-01T10:00:00  |
      When 未認證用戶查詢媒體列表，after 為 "2026-01-10T00:00:00"
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

    Example: 組合 after 和 before 篩選日期範圍
      Given 系統中有以下媒體：
        | id      | author | title  | media_type | mime_type  | status  | date                 |
        | MED-001 | Alice  | Old    | image      | image/jpeg | inherit | 2026-01-01T10:00:00  |
        | MED-002 | Alice  | Mid    | image      | image/png  | inherit | 2026-01-15T10:00:00  |
        | MED-003 | Alice  | New    | image      | image/gif  | inherit | 2026-02-01T10:00:00  |
      When 未認證用戶查詢媒體列表，after 為 "2026-01-10T00:00:00"，before 為 "2026-01-20T00:00:00"
      Then 操作成功
      And 查詢結果應包含 1 筆媒體
      And 第 1 筆媒體的標題應為 "Mid"

  # ==========================================================
  # Include / Exclude 媒體 ID
  # ==========================================================

  Rule: 後置（篩選）- 支援依媒體 ID 包含與排除

    Example: 僅包含指定媒體 ID
      Given 系統中有以下媒體：
        | id      | author | title    | media_type | mime_type  | status  |
        | MED-001 | Alice  | Media 1  | image      | image/jpeg | inherit |
        | MED-002 | Alice  | Media 2  | image      | image/png  | inherit |
        | MED-003 | Alice  | Media 3  | video      | video/mp4  | inherit |
      When 未認證用戶查詢媒體列表，include 為 ["MED-001", "MED-003"]
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

    Example: 排除指定媒體 ID
      Given 系統中有以下媒體：
        | id      | author | title    | media_type | mime_type  | status  |
        | MED-001 | Alice  | Media 1  | image      | image/jpeg | inherit |
        | MED-002 | Alice  | Media 2  | image      | image/png  | inherit |
        | MED-003 | Alice  | Media 3  | video      | video/mp4  | inherit |
      When 未認證用戶查詢媒體列表，exclude 為 ["MED-002"]
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

  # ==========================================================
  # 依附加文章篩選 (parent/post)
  # ==========================================================

  Rule: 後置（篩選）- 支援依附加文章篩選

    Example: 篩選附加到特定文章的媒體
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Post 1  | PUBLISH |
        | POST-002 | Alice  | Post 2  | PUBLISH |
      And 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  | post     |
        | MED-001 | Alice  | Photo 1   | image      | image/jpeg | inherit | POST-001 |
        | MED-002 | Alice  | Photo 2   | image      | image/png  | inherit | POST-002 |
        | MED-003 | Alice  | Photo 3   | image      | image/gif  | inherit | POST-001 |
      When 未認證用戶查詢媒體列表，篩選附加文章為 "POST-001"
      Then 操作成功
      And 查詢結果應包含 2 筆媒體

    Example: 篩選未附加到任何文章的媒體
      Given 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  | post     |
        | MED-001 | Alice  | Attached  | image      | image/jpeg | inherit | POST-001 |
        | MED-002 | Alice  | Unattach  | image      | image/png  | inherit |          |
      When 未認證用戶查詢媒體列表，篩選附加文章為 0
      Then 操作成功
      And 查詢結果應包含 1 筆媒體
      And 第 1 筆媒體的標題應為 "Unattach"

  # ==========================================================
  # Slug 篩選
  # ==========================================================

  Rule: 後置（篩選）- 支援依 slug 篩選

    Example: 依 slug 篩選媒體
      Given 系統中有以下媒體：
        | id      | author | title   | slug        | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | sunset-photo| image      | image/jpeg | inherit |
        | MED-002 | Alice  | Video   | my-video    | video      | video/mp4  | inherit |
      When 未認證用戶查詢媒體列表，slug 為 ["sunset-photo"]
      Then 操作成功
      And 查詢結果應包含 1 筆媒體
      And 第 1 筆媒體的標題應為 "Photo"

  # ==========================================================
  # Context 篩選
  # ==========================================================

  Rule: 前置（context）- edit context 需認證

    Example: 未認證用戶無法使用 edit context 查詢媒體列表
      When 未認證用戶查詢媒體列表，context 為 "edit"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Author 可使用 edit context 查詢自己的媒體
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 查詢媒體列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 筆媒體的 title 應包含 raw 欄位

    Example: Editor 可使用 edit context 查詢所有媒體
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Charlie" 查詢媒體列表，context 為 "edit"
      Then 操作成功
      And 查詢結果中第 1 筆媒體的 title 應包含 raw 欄位

  # ==========================================================
  # 依狀態篩選 (status) — 需認證
  # ==========================================================

  Rule: 前置（權限）- 依狀態篩選需認證

    Example: 未認證用戶無法篩選 trash 狀態
      When 未認證用戶查詢媒體列表，篩選狀態為 "trash"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Author 可篩選自己的 trash 媒體
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Trashed   | image      | image/jpeg | trash   |
        | MED-002 | Alice  | Active    | image      | image/png  | inherit |
      When 用戶 "Alice" 查詢媒體列表，篩選狀態為 "trash"
      Then 操作成功
      And 查詢結果應包含 1 筆媒體
      And 第 1 筆媒體的標題應為 "Trashed"
