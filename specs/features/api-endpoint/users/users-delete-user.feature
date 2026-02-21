Feature: 刪除用戶
  作為系統管理員
  我想要刪除用戶
  以便移除不需要的帳號

  # 參考: https://developer.wordpress.org/rest-api/reference/users/#delete-a-user

  Background:
    Given 用戶 "Admin" 認證成功，角色為 "ADMINISTRATOR"

  # ==========================================================
  # 認證與權限
  # ==========================================================

  Rule: 前置（認證）- 用戶必須已認證

    Example: 未認證用戶無法刪除用戶
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
      When 未認證用戶刪除用戶 "USER-01"，force 為 true，reassign 為 "Admin"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（角色）- 僅 Administrator 可刪除用戶

    Example: Editor 無法刪除用戶
      Given 用戶 "Charlie" 認證成功，角色為 "EDITOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Charlie" 刪除用戶 "USER-01"，force 為 true，reassign 為 "Charlie"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法刪除用戶
      Given 用戶 "Bob" 認證成功，角色為 "AUTHOR"
      And 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Bob" 刪除用戶 "USER-01"，force 為 true，reassign 為 "Bob"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法刪除用戶
      Given 用戶 "Eve" 認證成功，角色為 "SUBSCRIBER"
      And 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Eve" 刪除用戶 "USER-01"，force 為 true，reassign 為 "Eve"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  # ==========================================================
  # force=true 必填
  # ==========================================================

  Rule: 前置（參數）- force=true 為必填（用戶不支援回收桶）

    Example: 未提供 force=true 無法刪除用戶
      Given 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Admin" 刪除用戶 "USER-01"，reassign 為 "Admin"
      Then 操作失敗
      And 錯誤訊息應為 "force is required to delete a user"

    Example: force=false 無法刪除用戶
      Given 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Admin" 刪除用戶 "USER-01"，force 為 false，reassign 為 "Admin"
      Then 操作失敗
      And 錯誤訊息應為 "force is required to delete a user"

  # ==========================================================
  # reassign 必填
  # ==========================================================

  Rule: 前置（參數）- reassign 為必填

    Example: 未提供 reassign 無法刪除用戶
      Given 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Admin" 刪除用戶 "USER-01"，force 為 true
      Then 操作失敗
      And 錯誤訊息應為 "reassign is required"

    Example: reassign 指定不存在的用戶應失敗
      Given 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Admin" 刪除用戶 "USER-01"，force 為 true，reassign 為 "NONEXIST"
      Then 操作失敗
      And 錯誤訊息應為 "reassign user not found"

  # ==========================================================
  # 不可刪除自己
  # ==========================================================

  Rule: 前置（限制）- 不可刪除自己

    Example: Administrator 無法刪除自己
      When 用戶 "Admin" 刪除自己，force 為 true，reassign 為 "USER-01"
      Then 操作失敗
      And 錯誤訊息應為 "cannot delete self"

  # ==========================================================
  # 不存在的用戶
  # ==========================================================

  Rule: 前置（存在性）- 用戶必須存在

    Example: 刪除不存在的用戶回傳 404
      When 用戶 "Admin" 刪除用戶 "NONEXIST"，force 為 true，reassign 為 "Admin"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  # ==========================================================
  # 成功刪除
  # ==========================================================

  Rule: 後置（刪除）- 成功刪除用戶並轉移內容

    Example: 刪除用戶並將內容轉移至指定用戶
      Given 系統中有以下用戶：
        | id      | username | name  | roles  |
        | USER-01 | alice    | Alice | author |
        | USER-02 | bob      | Bob   | author |
      And 用戶 "USER-01" 有以下文章：
        | id       | title        | status  |
        | POST-001 | Alice Post 1 | PUBLISH |
        | POST-002 | Alice Post 2 | DRAFT   |
      When 用戶 "Admin" 刪除用戶 "USER-01"，force 為 true，reassign 為 "USER-02"
      Then 操作成功
      And 系統中應不存在用戶 "USER-01"
      And 文章 "POST-001" 的 author 應為用戶 "USER-02" 的 ID
      And 文章 "POST-002" 的 author 應為用戶 "USER-02" 的 ID

    Example: 刪除無內容的用戶
      Given 系統中有以下用戶：
        | id      | username | name    | roles      |
        | USER-01 | alice    | Alice   | author     |
        | USER-02 | charlie  | Charlie | subscriber |
      When 用戶 "Admin" 刪除用戶 "USER-02"，force 為 true，reassign 為 "USER-01"
      Then 操作成功
      And 系統中應不存在用戶 "USER-02"

    Example: 刪除後回傳被刪除用戶的資訊
      Given 系統中有以下用戶：
        | id      | username | name  | roles      |
        | USER-01 | alice    | Alice | subscriber |
      When 用戶 "Admin" 刪除用戶 "USER-01"，force 為 true，reassign 為 "Admin"
      Then 操作成功
      And 查詢結果應包含欄位 "deleted" 為 true
      And 查詢結果的 previous 應包含欄位 "name" 為 "Alice"

  # ==========================================================
  # 刪除不同角色的用戶
  # ==========================================================

  Rule: 後置（刪除）- 可刪除任何角色的用戶

    Example: 刪除 Editor 角色用戶
      Given 系統中有以下用戶：
        | id      | username | name    | roles  |
        | USER-01 | editor1  | Editor1 | editor |
      When 用戶 "Admin" 刪除用戶 "USER-01"，force 為 true，reassign 為 "Admin"
      Then 操作成功
      And 系統中應不存在用戶 "USER-01"

    Example: 刪除另一個 Administrator 角色用戶
      Given 系統中有以下用戶：
        | id      | username | name   | roles         |
        | USER-01 | admin2   | Admin2 | administrator |
      When 用戶 "Admin" 刪除用戶 "USER-01"，force 為 true，reassign 為 "Admin"
      Then 操作成功
      And 系統中應不存在用戶 "USER-01"
