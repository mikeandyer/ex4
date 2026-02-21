Feature: 刪除文章
  作為文章作者或編輯
  我想要刪除文章
  以便移除不需要的內容

  # 參考: https://developer.wordpress.org/rest-api/reference/posts/#delete-a-post

  Background:
    Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除文章
      Given 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      When 未認證用戶刪除文章 "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（權限）- 只有作者本人或 Editor 以上可刪除

    Example: 作者可刪除自己的文章
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Alice" 刪除文章 "POST-001"
      Then 操作成功

    Example: Editor 可刪除他人的文章
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Charlie" 刪除文章 "POST-001"
      Then 操作成功

    Example: 其他 Author 無法刪除他人的文章
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Bob" 刪除文章 "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 文章必須存在

    Example: 刪除不存在的文章回傳 404
      When 用戶 "Alice" 刪除文章 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ==========================================================
  # 移至回收桶（預設行為）
  # ==========================================================

  Rule: 後置（回收桶）- 預設刪除移至回收桶

    Example: 刪除文章預設移至回收桶
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Alice" 刪除文章 "POST-001"
      Then 操作成功
      And 文章 "POST-001" 的狀態應為 "TRASH"

    Example: 刪除後回傳文章資訊（含 TRASH 狀態）
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Alice" 刪除文章 "POST-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

    Example: 回收桶中的文章仍可被作者查詢
      Given 系統中有以下文章：
        | id       | author | title        | status |
        | POST-001 | Alice  | Trashed Post | TRASH  |
      When 用戶 "Alice" 查詢文章 "POST-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除

    Example: 永久刪除 trash 文章
      Given 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | TRASH  |
      When 用戶 "Alice" 永久刪除文章 "POST-001"
      Then 操作成功
      And 系統中應不存在文章 "POST-001"

    Example: 可永久刪除非 trash 狀態的文章
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Alice" 永久刪除文章 "POST-001"
      Then 操作成功
      And 系統中應不存在文章 "POST-001"

    Example: 永久刪除同時移除分類和標籤關聯
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      And 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      And 文章 "POST-001" 關聯標籤 "TAG-01"
      When 用戶 "Alice" 永久刪除文章 "POST-001"
      Then 操作成功
      And 系統中應不存在文章 "POST-001"

    Example: 永久刪除同時移除 post_meta
      Given 系統中有以下文章：
        | id       | author | title   | status |
        | POST-001 | Alice  | My Post | DRAFT  |
      And 文章 "POST-001" 有 meta "custom_key" 為 "custom_value"
      When 用戶 "Alice" 永久刪除文章 "POST-001"
      Then 操作成功
      And 系統中應不存在文章 "POST-001"

  # ==========================================================
  # 從回收桶還原
  # ==========================================================

  Rule: 後置（還原）- 可從回收桶還原文章

    Example: 從回收桶還原文章
      Given 系統中有以下文章：
        | id       | author | title        | status |
        | POST-001 | Alice  | Trashed Post | TRASH  |
      When 用戶 "Alice" 還原文章 "POST-001"
      Then 操作成功
      And 文章 "POST-001" 的狀態應為 "DRAFT"

    Example: Editor 可還原他人的回收桶文章
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下文章：
        | id       | author | title        | status |
        | POST-001 | Alice  | Trashed Post | TRASH  |
      When 用戶 "Charlie" 還原文章 "POST-001"
      Then 操作成功
      And 文章 "POST-001" 的狀態應為 "DRAFT"

    Example: 還原後保留分類和標籤關聯
      Given 系統中有以下分類：
        | id     | name | slug |
        | CAT-01 | 技術 | tech |
      And 系統中有以下文章：
        | id       | author | title        | status |
        | POST-001 | Alice  | Trashed Post | TRASH  |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      When 用戶 "Alice" 還原文章 "POST-001"
      Then 操作成功
      And 文章 "POST-001" 的 categories 應包含 "CAT-01"

  Rule: 前置（狀態）- 非 trash 狀態的文章無法還原

    Example: 非 trash 文章無法還原
      Given 系統中有以下文章：
        | id       | author | title   | status  |
        | POST-001 | Alice  | My Post | PUBLISH |
      When 用戶 "Alice" 還原文章 "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "post is not in trash"

  Rule: 前置（認證）- 還原需要認證

    Example: 未認證用戶無法還原文章
      Given 系統中有以下文章：
        | id       | author | title        | status |
        | POST-001 | Alice  | Trashed Post | TRASH  |
      When 未認證用戶還原文章 "POST-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（存在性）- 還原時文章必須存在

    Example: 還原不存在的文章回傳 404
      When 用戶 "Alice" 還原文章 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"
