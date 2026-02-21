Feature: 刪除區塊
  作為編輯以上角色的用戶
  我想要刪除可重複使用區塊
  以便移除不再需要的區塊

  # 參考: https://developer.wordpress.org/rest-api/reference/blocks/#delete-a-block

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除區塊
      Given 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | My Block   | DRAFT  |
      When 未認證用戶刪除區塊 "BLK-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Editor 以上可刪除區塊

    Example: Subscriber 無法刪除區塊
      Given 用戶 "Frank" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Frank" 刪除區塊 "BLK-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除區塊
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Alice" 刪除區塊 "BLK-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除區塊
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Dave" 刪除區塊 "BLK-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 區塊必須存在

    Example: 刪除不存在的區塊回傳 404
      When 用戶 "Charlie" 刪除區塊 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  # ==========================================================
  # 移至回收桶（預設行為）
  # ==========================================================

  Rule: 後置（回收桶）- 預設刪除移至回收桶

    Example: 刪除區塊預設移至回收桶
      Given 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Charlie" 刪除區塊 "BLK-001"
      Then 操作成功
      And 區塊 "BLK-001" 的狀態應為 "TRASH"

    Example: 刪除後回傳區塊資訊（含 TRASH 狀態）
      Given 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Charlie" 刪除區塊 "BLK-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

    Example: 回收桶中的區塊仍可被 Editor 查詢
      Given 系統中有以下區塊：
        | id      | author  | title         | status |
        | BLK-001 | Charlie | Trashed Block | TRASH  |
      When 用戶 "Charlie" 查詢區塊 "BLK-001"
      Then 操作成功
      And 查詢結果應包含欄位 "status" 為 "trash"

    Example: 從 draft 狀態刪除也移至回收桶
      Given 系統中有以下區塊：
        | id      | author  | title       | status |
        | BLK-001 | Charlie | Draft Block | DRAFT  |
      When 用戶 "Charlie" 刪除區塊 "BLK-001"
      Then 操作成功
      And 區塊 "BLK-001" 的狀態應為 "TRASH"

  # ==========================================================
  # 永久刪除 (force=true)
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除

    Example: 永久刪除 trash 區塊
      Given 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | My Block   | TRASH  |
      When 用戶 "Charlie" 永久刪除區塊 "BLK-001"
      Then 操作成功
      And 系統中應不存在區塊 "BLK-001"

    Example: 可永久刪除非 trash 狀態的區塊
      Given 系統中有以下區塊：
        | id      | author  | title      | status  |
        | BLK-001 | Charlie | My Block   | PUBLISH |
      When 用戶 "Charlie" 永久刪除區塊 "BLK-001"
      Then 操作成功
      And 系統中應不存在區塊 "BLK-001"

    Example: 永久刪除同時移除 post_meta
      Given 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | My Block   | DRAFT  |
      And 區塊 "BLK-001" 有 meta "sync_status" 為 "synced"
      When 用戶 "Charlie" 永久刪除區塊 "BLK-001"
      Then 操作成功
      And 系統中應不存在區塊 "BLK-001"

    Example: Administrator 可永久刪除區塊
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下區塊：
        | id      | author  | title      | status |
        | BLK-001 | Charlie | My Block   | TRASH  |
      When 用戶 "Admin" 永久刪除區塊 "BLK-001"
      Then 操作成功
      And 系統中應不存在區塊 "BLK-001"

  # ==========================================================
  # 永久刪除不存在的區塊
  # ==========================================================

  Rule: 前置（存在性）- 永久刪除時區塊必須存在

    Example: 永久刪除不存在的區塊回傳 404
      When 用戶 "Charlie" 永久刪除區塊 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"
