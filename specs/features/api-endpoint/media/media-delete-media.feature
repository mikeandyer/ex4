Feature: 刪除媒體
  作為媒體上傳者或編輯
  我想要刪除媒體
  以便移除不需要的媒體檔案

  # 參考: https://developer.wordpress.org/rest-api/reference/media/#delete-a-media-item

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除媒體
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 未認證用戶刪除媒體 "MED-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 只有上傳者或 Editor 以上可刪除

    Example: 上傳者可刪除自己的媒體
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 刪除媒體 "MED-001"
      Then 操作成功

    Example: Editor 可刪除他人的媒體
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Charlie" 刪除媒體 "MED-001"
      Then 操作成功

    Example: Administrator 可刪除他人的媒體
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Admin" 刪除媒體 "MED-001"
      Then 操作成功

    Example: 其他 Author 無法刪除他人的媒體
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Bob" 刪除媒體 "MED-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除媒體
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Bob" 刪除媒體 "MED-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除媒體
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Dave" 刪除媒體 "MED-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 媒體必須存在

    Example: 刪除不存在的媒體回傳 404
      When 用戶 "Alice" 刪除媒體 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "media not found"

  # ==========================================================
  # 移至回收桶（預設行為）
  # ==========================================================

  Rule: 後置（回收桶）- 預設刪除移至回收桶

    Example: 刪除媒體預設移至回收桶
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 刪除媒體 "MED-001"
      Then 操作成功
      And 媒體 "MED-001" 的 status 應為 "trash"

    Example: 刪除後回傳媒體資訊（含 trash 狀態）
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 刪除媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

    Example: 回收桶中的媒體仍可被上傳者查詢
      Given 系統中有以下媒體：
        | id      | author | title         | media_type | mime_type  | status |
        | MED-001 | Alice  | Trashed Photo | image      | image/jpeg | trash  |
      When 用戶 "Alice" 查詢媒體 "MED-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除

    Example: 永久刪除 trash 媒體
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | trash  |
      When 用戶 "Alice" 永久刪除媒體 "MED-001"
      Then 操作成功
      And 系統中應不存在媒體 "MED-001"

    Example: 可永久刪除非 trash 狀態的媒體
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 永久刪除媒體 "MED-001"
      Then 操作成功
      And 系統中應不存在媒體 "MED-001"

    Example: 永久刪除同時移除實體檔案
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      When 用戶 "Alice" 永久刪除媒體 "MED-001"
      Then 操作成功
      And 系統中應不存在媒體 "MED-001"
      And 媒體 "MED-001" 的實體檔案應已從磁碟移除

    Example: 永久刪除同時移除 post_meta
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit |
      And 媒體 "MED-001" 有 meta "copyright" 為 "2026 Alice"
      When 用戶 "Alice" 永久刪除媒體 "MED-001"
      Then 操作成功
      And 系統中應不存在媒體 "MED-001"

    Example: 永久刪除已附加到文章的媒體，文章不受影響
      Given 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Test Post | PUBLISH |
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  | post     |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | inherit | POST-001 |
      When 用戶 "Alice" 永久刪除媒體 "MED-001"
      Then 操作成功
      And 系統中應不存在媒體 "MED-001"
      And 文章 "POST-001" 仍然存在

  # ==========================================================
  # 各種媒體類型刪除
  # ==========================================================

  Rule: 後置（媒體類型）- 可刪除各種類型的媒體

    Example: 刪除影片媒體
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type | status  |
        | MED-001 | Alice  | Video   | video      | video/mp4 | inherit |
      When 用戶 "Alice" 刪除媒體 "MED-001"
      Then 操作成功
      And 媒體 "MED-001" 的 status 應為 "trash"

    Example: 刪除音訊媒體
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status  |
        | MED-001 | Alice  | Song    | audio      | audio/mpeg | inherit |
      When 用戶 "Alice" 刪除媒體 "MED-001"
      Then 操作成功
      And 媒體 "MED-001" 的 status 應為 "trash"

    Example: 刪除 PDF 文件
      Given 系統中有以下媒體：
        | id      | author | title      | media_type  | mime_type       | status  |
        | MED-001 | Alice  | Document   | application | application/pdf | inherit |
      When 用戶 "Alice" 刪除媒體 "MED-001"
      Then 操作成功
      And 媒體 "MED-001" 的 status 應為 "trash"

  # ----------------------------------------------------------

  Rule: 前置（權限）- 永久刪除需上傳者或 Editor+ 認證

    Example: 其他 Author 無法永久刪除他人的媒體
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | trash  |
      When 用戶 "Bob" 永久刪除媒體 "MED-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: 未認證用戶無法永久刪除媒體
      Given 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | trash  |
      When 未認證用戶永久刪除媒體 "MED-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

    Example: Editor 可永久刪除他人的媒體
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下媒體：
        | id      | author | title   | media_type | mime_type  | status |
        | MED-001 | Alice  | Photo   | image      | image/jpeg | trash  |
      When 用戶 "Charlie" 永久刪除媒體 "MED-001"
      Then 操作成功
      And 系統中應不存在媒體 "MED-001"
