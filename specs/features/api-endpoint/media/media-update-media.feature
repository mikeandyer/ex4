Feature: 更新媒體
  作為媒體上傳者或編輯
  我想要更新媒體的標題、替代文字、說明等屬性
  以便改善媒體資訊

  # 參考: https://developer.wordpress.org/rest-api/reference/media/#update-a-media-item

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法更新媒體
      Given 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Old Title | image      | image/jpeg | inherit |
      When 未認證用戶更新媒體 "MED-001"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 只有上傳者或 Editor 以上可更新

    Example: 上傳者可更新自己的媒體
      Given 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Old Title | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"，標題為 "New Title"
      Then 操作成功
      And 媒體 "MED-001" 的 title rendered 應為 "New Title"

    Example: Editor 可更新他人的媒體
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Old Title | image      | image/jpeg | inherit |
      When 用戶 "Charlie" 更新媒體 "MED-001"，標題為 "Editor Changed"
      Then 操作成功
      And 媒體 "MED-001" 的 title rendered 應為 "Editor Changed"

    Example: 其他 Author 無法更新他人的媒體
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Old Title | image      | image/jpeg | inherit |
      When 用戶 "Bob" 更新媒體 "MED-001"，標題為 "Hacked"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法更新媒體
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Old Title | image      | image/jpeg | inherit |
      When 用戶 "Bob" 更新媒體 "MED-001"，標題為 "Cannot Edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法更新媒體
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Old Title | image      | image/jpeg | inherit |
      When 用戶 "Dave" 更新媒體 "MED-001"，標題為 "Cannot Edit"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 媒體必須存在

    Example: 更新不存在的媒體回傳 404
      When 用戶 "Alice" 更新媒體 "NONEXIST"，標題為 "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  # ==========================================================
  # 更新標題
  # ==========================================================

  Rule: 後置（更新）- 可更新媒體標題

    Example: 更新媒體標題
      Given 系統中有以下媒體：
        | id      | author | title     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Old Title | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | title     |
        | New Title |
      Then 操作成功
      And 媒體 "MED-001" 的 title rendered 應為 "New Title"

  # ==========================================================
  # 更新替代文字 (alt_text)
  # ==========================================================

  Rule: 後置（更新）- 可更新替代文字

    Example: 更新媒體的 alt_text
      Given 系統中有以下媒體：
        | id      | author | title   | alt_text  | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | Old alt   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | alt_text        |
        | New alt text    |
      Then 操作成功
      And 媒體 "MED-001" 的 alt_text 應為 "New alt text"

    Example: 清除 alt_text（傳入空字串）
      Given 系統中有以下媒體：
        | id      | author | title   | alt_text       | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | Some alt text  | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | alt_text |
        |          |
      Then 操作成功
      And 媒體 "MED-001" 的 alt_text 應為 ""

  # ==========================================================
  # 更新說明文字 (caption)
  # ==========================================================

  Rule: 後置（更新）- 可更新說明文字

    Example: 更新媒體的 caption
      Given 系統中有以下媒體：
        | id      | author | title   | caption      | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | Old caption  | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | caption     |
        | New caption |
      Then 操作成功
      And 媒體 "MED-001" 的 caption raw 應為 "New caption"

  # ==========================================================
  # 更新描述 (description)
  # ==========================================================

  Rule: 後置（更新）- 可更新詳細描述

    Example: 更新媒體的 description
      Given 系統中有以下媒體：
        | id      | author | title   | description     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | Old description | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | description     |
        | New description |
      Then 操作成功
      And 媒體 "MED-001" 的 description raw 應為 "New description"

  # ==========================================================
  # 更新附加文章 (post)
  # ==========================================================

  Rule: 後置（更新）- 可變更媒體附加的文章

    Example: 將媒體附加到另一篇文章
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Post 1  | PUBLISH |
        | POST-002 | Alice  | Post 2  | PUBLISH |
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  | post     |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit | POST-001 |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | post     |
        | POST-002 |
      Then 操作成功
      And 媒體 "MED-001" 的 post 應為 "POST-002"

    Example: 將媒體從文章中分離（post 設為 0）
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | Post 1  | PUBLISH |
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  | post     |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit | POST-001 |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | post |
        | 0    |
      Then 操作成功
      And 媒體 "MED-001" 的 post 應為 0

  # ==========================================================
  # 更新 comment_status / ping_status
  # ==========================================================

  Rule: 後置（更新）- 可更新留言與 pingback 狀態

    Example: 更新留言狀態為 closed
      Given 系統中有以下媒體：
        | id      | author | title   | comment_status | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | open           | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | comment_status |
        | closed         |
      Then 操作成功
      And 媒體 "MED-001" 的 comment_status 應為 "closed"

    Example: 更新 ping status 為 closed
      Given 系統中有以下媒體：
        | id      | author | title   | ping_status | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | open        | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | ping_status |
        | closed      |
      Then 操作成功
      And 媒體 "MED-001" 的 ping_status 應為 "closed"

  # ==========================================================
  # 指定作者 (Editor+ only)
  # ==========================================================

  Rule: 前置（角色限制）- 只有 Editor 以上可變更上傳者

    Example: Editor 可將媒體轉讓給他人
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Charlie" 更新媒體 "MED-001"，author 為用戶 "Bob" 的 ID
      Then 操作成功
      And 媒體 "MED-001" 的 author 應為用戶 "Bob" 的 ID

    Example: Author 無法將媒體轉讓給他人
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"，author 為用戶 "Bob" 的 ID
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # Slug 更新
  # ==========================================================

  Rule: 後置（slug）- 可更新 slug

    Example: 更新媒體 slug
      Given 系統中有以下媒體：
        | id      | author | title   | slug      | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | old-photo | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | slug       |
        | new-photo  |
      Then 操作成功
      And 媒體 "MED-001" 的 slug 應為 "new-photo"

  # ==========================================================
  # Meta 自訂中繼資料
  # ==========================================================

  Rule: 後置（meta）- 可更新自訂中繼資料

    Example: 更新媒體的 meta
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"，meta 為 {"copyright": "2026 Alice"}
      Then 操作成功
      And 媒體 "MED-001" 的 meta 應包含 "copyright" 為 "2026 Alice"

  # ==========================================================
  # modified 自動更新
  # ==========================================================

  Rule: 後置（時間戳）- modified 自動更新

    Example: 更新媒體後 modified 應改變
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"，標題為 "Updated Photo"
      Then 操作成功
      And 媒體 "MED-001" 的 modified 應晚於建立時間

  # ==========================================================
  # 完整欄位更新
  # ==========================================================

  Rule: 後置（完整更新）- 可同時更新多個欄位

    Example: 同時更新標題、alt_text、caption 和 description
      Given 系統中有以下媒體：
        | id      | author | title     | alt_text | caption     | description     | media_type | mime_type  | status  |
        | MED-001 | Alice  | Old Title | Old alt  | Old caption | Old description | image      | image/jpeg | inherit |
      When 用戶 "Alice" 更新媒體 "MED-001"：
        | title     | alt_text | caption     | description     |
        | New Title | New alt  | New caption | New description |
      Then 操作成功
      And 媒體 "MED-001" 的 title rendered 應為 "New Title"
      And 媒體 "MED-001" 的 alt_text 應為 "New alt"
      And 媒體 "MED-001" 的 caption raw 應為 "New caption"
      And 媒體 "MED-001" 的 description raw 應為 "New description"
