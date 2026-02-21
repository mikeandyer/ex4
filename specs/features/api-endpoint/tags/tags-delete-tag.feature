Feature: 刪除標籤
  作為編輯以上角色的用戶
  我想要刪除標籤
  以便移除不需要的標籤

  # 參考: https://developer.wordpress.org/rest-api/reference/tags/#delete-a-tag

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 未認證用戶刪除標籤 "TAG-01"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 delete_categories 能力（Editor 以上）

    Example: Editor 可刪除標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 刪除標籤 "TAG-01"，force 為 true
      Then 操作成功

    Example: Author 無法刪除標籤
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Alice" 刪除標籤 "TAG-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除標籤
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Dave" 刪除標籤 "TAG-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除標籤
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Bob" 刪除標籤 "TAG-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 標籤必須存在

    Example: 刪除不存在的標籤回傳 404
      When 用戶 "Charlie" 刪除標籤 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "tag not found"

  # ==========================================================
  # force=true 必要性
  # ==========================================================

  Rule: 前置（force）- 刪除標籤必須帶 force=true

    Example: 未帶 force=true 無法刪除標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 刪除標籤 "TAG-01"
      Then 操作失敗
      And 錯誤訊息應為 "tags do not support trashing"

    Example: force=false 無法刪除標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 刪除標籤 "TAG-01"，force 為 false
      Then 操作失敗
      And 錯誤訊息應為 "tags do not support trashing"

  # ==========================================================
  # 永久刪除
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除標籤

    Example: 永久刪除標籤
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Charlie" 刪除標籤 "TAG-01"，force 為 true
      Then 操作成功
      And 系統中應不存在標籤 "TAG-01"

    Example: 刪除後回傳被刪除的標籤資訊
      Given 系統中有以下標籤：
        | id     | name   | slug   | description    |
        | TAG-01 | NextJS | nextjs | React 全端框架 |
      When 用戶 "Charlie" 刪除標籤 "TAG-01"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true
      And 查詢結果應包含欄位 "previous" 不為空

    Example: 刪除標籤同時移除文章關聯
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      And 系統中有以下文章：
        | id       | author | title       | status  |
        | POST-001 | Alice  | NextJS Post | PUBLISH |
      And 文章 "POST-001" 關聯標籤 "TAG-01"
      When 用戶 "Charlie" 刪除標籤 "TAG-01"，force 為 true
      Then 操作成功
      And 系統中應不存在標籤 "TAG-01"

    Example: 刪除標籤同時移除 term_meta
      Given 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      And 標籤 "TAG-01" 有 meta "color" 為 "blue"
      When 用戶 "Charlie" 刪除標籤 "TAG-01"，force 為 true
      Then 操作成功
      And 系統中應不存在標籤 "TAG-01"

  # ==========================================================
  # Administrator 角色
  # ==========================================================

  Rule: 後置（角色）- Administrator 可刪除標籤

    Example: Administrator 刪除標籤
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下標籤：
        | id     | name   | slug   |
        | TAG-01 | NextJS | nextjs |
      When 用戶 "Admin" 刪除標籤 "TAG-01"，force 為 true
      Then 操作成功
      And 系統中應不存在標籤 "TAG-01"
