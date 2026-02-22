Feature: ApplyMediaQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- mediaType 若提供必須為 image、audio、video 或 application

    Example: 不支援的 mediaType 值操作失敗
      When 系統套用媒體查詢篩選，mediaType "unknown"
      Then 操作失敗
      And 錯誤訊息應為 "invalid media_type parameter"

  Rule: 前置（參數）- status 若提供必須為 inherit、private 或 trash

    Example: 不支援的 status 值操作失敗
      When 系統套用媒體查詢篩選，status "draft"
      Then 操作失敗
      And 錯誤訊息應為 "invalid status parameter"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 mediaType 時結果僅包含該大類的媒體

    Example: 篩選 image 類型
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，mediaType "image"
      And 系統中有媒體 "MEDIA-002"，file "video.mp4"，作者 "Alice"，mediaType "video"
      When 系統套用媒體查詢篩選，mediaType "image"
      Then 操作成功
      And 查詢結果應包含 Media "MEDIA-001"
      And 查詢結果不應包含 Media "MEDIA-002"

  Rule: 後置（狀態）- 指定 mimeType 時結果僅包含該 MIME 類型的媒體

    Example: 篩選 image/png 類型
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"，mimeType "image/jpeg"
      And 系統中有媒體 "MEDIA-002"，file "screenshot.png"，作者 "Alice"，mimeType "image/png"
      When 系統套用媒體查詢篩選，mimeType "image/png"
      Then 操作成功
      And 查詢結果應包含 Media "MEDIA-002"
      And 查詢結果不應包含 Media "MEDIA-001"

  Rule: 後置（狀態）- 指定 author 時結果僅包含該上傳者的媒體

    Example: 篩選特定上傳者
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"
      And 系統中有媒體 "MEDIA-002"，file "doc.pdf"，作者 "Bob"
      When 系統套用媒體查詢篩選，author "Alice"
      Then 操作成功
      And 查詢結果應包含 Media "MEDIA-001"
      And 查詢結果不應包含 Media "MEDIA-002"

  Rule: 後置（狀態）- 指定 authorExclude 時結果排除該上傳者的媒體

    Example: 排除特定上傳者
      Given 系統中有媒體 "MEDIA-001"，file "photo.jpg"，作者 "Alice"
      And 系統中有媒體 "MEDIA-002"，file "doc.pdf"，作者 "Bob"
      When 系統套用媒體查詢篩選，authorExclude "Alice"
      Then 操作成功
      And 查詢結果不應包含 Media "MEDIA-001"
      And 查詢結果應包含 Media "MEDIA-002"

  Rule: 後置（狀態）- 指定 search 時對標題與檔案名稱進行搜尋

    Example: 搜尋標題包含關鍵字的媒體
      Given 系統中有媒體 "MEDIA-001"，file "vacation-photo.jpg"，作者 "Alice"，title "Vacation Photo"
      And 系統中有媒體 "MEDIA-002"，file "work-doc.pdf"，作者 "Alice"，title "Work Document"
      When 系統套用媒體查詢篩選，search "vacation"
      Then 操作成功
      And 查詢結果應包含 Media "MEDIA-001"
      And 查詢結果不應包含 Media "MEDIA-002"

  Rule: 後置（狀態）- 指定 after 與 before 時篩選日期範圍

    Example: 組合 after 與 before 篩選日期範圍
      Given 系統中有媒體 "MEDIA-001"，file "old.jpg"，作者 "Alice"，上傳日期 "2024-01-01T00:00:00"
      And 系統中有媒體 "MEDIA-002"，file "recent.jpg"，作者 "Alice"，上傳日期 "2025-06-15T00:00:00"
      And 系統中有媒體 "MEDIA-003"，file "newest.jpg"，作者 "Alice"，上傳日期 "2025-12-01T00:00:00"
      When 系統套用媒體查詢篩選，after "2025-01-01T00:00:00"，before "2025-11-01T00:00:00"
      Then 操作成功
      And 查詢結果應包含 Media "MEDIA-002"
      And 查詢結果不應包含 Media "MEDIA-001"
      And 查詢結果不應包含 Media "MEDIA-003"

  Rule: 後置（狀態）- 指定 parent 為 0 時結果僅包含未附加到任何文章的媒體

    Example: parent 為 0 時僅回傳未附加的媒體
      Given 系統中有文章 "POST-001"，作者 "Alice"
      And 系統中有媒體 "MEDIA-001"，file "attached.jpg"，作者 "Alice"，post "POST-001"
      And 系統中有媒體 "MEDIA-002"，file "unattached.jpg"，作者 "Alice"，post 0
      When 系統套用媒體查詢篩選，parent 0
      Then 操作成功
      And 查詢結果應包含 Media "MEDIA-002"
      And 查詢結果不應包含 Media "MEDIA-001"
