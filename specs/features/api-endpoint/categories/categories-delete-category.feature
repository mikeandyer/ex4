Feature: 刪除分類
  作為編輯以上角色的用戶
  我想要刪除分類
  以便移除不需要的分類

  # 參考: https://developer.wordpress.org/rest-api/reference/categories/#delete-a-category

  Background:
    Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 未認證用戶刪除分類 "CAT-01"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 需要 delete_categories 能力（Editor 以上）

    Example: Editor 可刪除分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 刪除分類 "CAT-01"，force 為 true
      Then 操作成功

    Example: Author 無法刪除分類
      Given 用戶 "Alice" 認證成功，角色為 "AUTHOR"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Alice" 刪除分類 "CAT-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Contributor 無法刪除分類
      Given 用戶 "Dave" 認證成功，角色為 "CONTRIBUTOR"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Dave" 刪除分類 "CAT-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除分類
      Given 用戶 "Bob" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Bob" 刪除分類 "CAT-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（存在性）- 分類必須存在

    Example: 刪除不存在的分類回傳 404
      When 用戶 "Charlie" 刪除分類 "NONEXIST"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "category not found"

  # ==========================================================
  # force=true 必要性
  # ==========================================================

  Rule: 前置（force）- 刪除分類必須帶 force=true

    Example: 未帶 force=true 無法刪除分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 刪除分類 "CAT-01"
      Then 操作失敗
      And 錯誤訊息應為 "categories do not support trashing"

    Example: force=false 無法刪除分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 刪除分類 "CAT-01"，force 為 false
      Then 操作失敗
      And 錯誤訊息應為 "categories do not support trashing"

  # ==========================================================
  # 永久刪除
  # ==========================================================

  Rule: 後置（永久刪除）- force=true 時永久刪除分類

    Example: 永久刪除分類
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Charlie" 刪除分類 "CAT-01"，force 為 true
      Then 操作成功
      And 系統中應不存在分類 "CAT-01"

    Example: 刪除後回傳被刪除的分類資訊
      Given 系統中有以下分類：
        | id     | name   | slug   | description | parent |
        | CAT-01 | 技術   | tech   | 技術文章    | 0      |
      When 用戶 "Charlie" 刪除分類 "CAT-01"，force 為 true
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true
      And 查詢結果應包含欄位 "previous" 不為空

    Example: 刪除分類同時移除文章關聯
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      And 系統中有以下文章：
        | id       | author | title     | status  |
        | POST-001 | Alice  | Tech Post | PUBLISH |
      And 文章 "POST-001" 關聯分類 "CAT-01"
      When 用戶 "Charlie" 刪除分類 "CAT-01"，force 為 true
      Then 操作成功
      And 系統中應不存在分類 "CAT-01"

    Example: 刪除分類同時移除 term_meta
      Given 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      And 分類 "CAT-01" 有 meta "icon" 為 "code"
      When 用戶 "Charlie" 刪除分類 "CAT-01"，force 為 true
      Then 操作成功
      And 系統中應不存在分類 "CAT-01"

  # ==========================================================
  # 刪除有子分類的父分類
  # ==========================================================

  Rule: 後置（階層）- 刪除父分類時子分類的 parent 歸零

    Example: 刪除父分類後子分類的 parent 變為 0
      Given 系統中有以下分類：
        | id     | name   | slug     | parent |
        | CAT-01 | 技術   | tech     | 0      |
        | CAT-02 | 前端   | frontend | CAT-01 |
        | CAT-03 | 後端   | backend  | CAT-01 |
      When 用戶 "Charlie" 刪除分類 "CAT-01"，force 為 true
      Then 操作成功
      And 系統中應不存在分類 "CAT-01"
      And 分類 "CAT-02" 的 parent 應為 0
      And 分類 "CAT-03" 的 parent 應為 0

  # ==========================================================
  # Administrator 角色
  # ==========================================================

  Rule: 後置（角色）- Administrator 可刪除分類

    Example: Administrator 刪除分類
      Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"
      And 系統中有以下分類：
        | id     | name   | slug   | parent |
        | CAT-01 | 技術   | tech   | 0      |
      When 用戶 "Admin" 刪除分類 "CAT-01"，force 為 true
      Then 操作成功
      And 系統中應不存在分類 "CAT-01"
