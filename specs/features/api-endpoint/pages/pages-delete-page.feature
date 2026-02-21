Feature: 刪除頁面
  作為頁面作者或編輯
  我想要刪除頁面
  以便移除不需要的內容

  # 參考: https://developer.wordpress.org/rest-api/reference/pages/#delete-a-page

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除頁面
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      When 未認證用戶刪除頁面 "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 只有作者本人或 Editor 以上可刪除

    Example: 作者可刪除自己的頁面
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Alice" 刪除頁面 "PAGE-001"
      Then 操作成功

    Example: Editor 可刪除他人的頁面
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Charlie" 刪除頁面 "PAGE-001"
      Then 操作成功

    Example: 其他 Author 無法刪除他人的頁面
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Bob" 刪除頁面 "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 頁面必須存在

    Example: 刪除不存在的頁面回傳 404
      When 用戶 "Alice" 刪除頁面 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  # ==========================================================
  # 移至回收桶（預設行為）
  # ==========================================================

  Rule: 後置（回收桶）- 預設刪除移至回收桶

    Example: 刪除頁面預設移至回收桶
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Alice" 刪除頁面 "PAGE-001"
      Then 操作成功
      And 頁面 "PAGE-001" 的狀態應為 "TRASH"

    Example: 刪除後回傳頁面資訊（含 TRASH 狀態）
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Alice" 刪除頁面 "PAGE-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

    Example: 回收桶中的頁面仍可被作者查詢
      Given 系統中有以下頁面：
        | id       | author | title        | status |
        | PAGE-001 | Alice  | Trashed Page | TRASH  |
      When 用戶 "Alice" 查詢頁面 "PAGE-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除

    Example: 永久刪除 trash 頁面
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | TRASH  |
      When 用戶 "Alice" 永久刪除頁面 "PAGE-001"
      Then 操作成功
      And 系統中應不存在頁面 "PAGE-001"

    Example: 可永久刪除非 trash 狀態的頁面
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Alice" 永久刪除頁面 "PAGE-001"
      Then 操作成功
      And 系統中應不存在頁面 "PAGE-001"

    Example: 永久刪除同時移除 post_meta
      Given 系統中有以下頁面：
        | id       | author | title   | status |
        | PAGE-001 | Alice  | My Page | DRAFT  |
      And 頁面 "PAGE-001" 有 meta "custom_key" 為 "custom_value"
      When 用戶 "Alice" 永久刪除頁面 "PAGE-001"
      Then 操作成功
      And 系統中應不存在頁面 "PAGE-001"

    Example: 永久刪除父頁面時子頁面的 parent 設為 0
      Given 系統中有以下頁面：
        | id       | author | title       | parent   | status  |
        | PAGE-001 | Alice  | Parent Page |          | PUBLISH |
        | PAGE-002 | Alice  | Child Page  | PAGE-001 | PUBLISH |
      When 用戶 "Alice" 永久刪除頁面 "PAGE-001"
      Then 操作成功
      And 系統中應不存在頁面 "PAGE-001"
      And 頁面 "PAGE-002" 的 parent 應為 0

  # ==========================================================
  # 從回收桶還原
  # ==========================================================

  Rule: 後置（還原）- 可從回收桶還原頁面

    Example: 從回收桶還原頁面
      Given 系統中有以下頁面：
        | id       | author | title        | status |
        | PAGE-001 | Alice  | Trashed Page | TRASH  |
      When 用戶 "Alice" 還原頁面 "PAGE-001"
      Then 操作成功
      And 頁面 "PAGE-001" 的狀態應為 "DRAFT"

    Example: Editor 可還原他人的回收桶頁面
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下頁面：
        | id       | author | title        | status |
        | PAGE-001 | Alice  | Trashed Page | TRASH  |
      When 用戶 "Charlie" 還原頁面 "PAGE-001"
      Then 操作成功
      And 頁面 "PAGE-001" 的狀態應為 "DRAFT"

    Example: 還原後保留父頁面階層關係
      Given 系統中有以下頁面：
        | id       | author | title        | parent   | status  |
        | PAGE-001 | Alice  | Parent Page  |          | PUBLISH |
        | PAGE-002 | Alice  | Trashed Child| PAGE-001 | TRASH   |
      When 用戶 "Alice" 還原頁面 "PAGE-002"
      Then 操作成功
      And 頁面 "PAGE-002" 的 parent 應為 "PAGE-001"

  Rule: 前置（狀態）- 非 trash 狀態的頁面無法還原

    Example: 非 trash 頁面無法還原
      Given 系統中有以下頁面：
        | id       | author | title   | status  |
        | PAGE-001 | Alice  | My Page | PUBLISH |
      When 用戶 "Alice" 還原頁面 "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "page is not in trash"

  Rule: 前置（認證）- 還原需要認證

    Example: 未認證用戶無法還原頁面
      Given 系統中有以下頁面：
        | id       | author | title        | status |
        | PAGE-001 | Alice  | Trashed Page | TRASH  |
      When 未認證用戶還原頁面 "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（存在性）- 還原時頁面必須存在

    Example: 還原不存在的頁面回傳 404
      When 用戶 "Alice" 還原頁面 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"
