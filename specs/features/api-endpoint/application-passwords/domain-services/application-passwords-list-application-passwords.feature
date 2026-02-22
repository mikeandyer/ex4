Feature: ListApplicationPasswords

  Background:
    Given 系統中有以下用戶：
      | userId  | username | name  | role          |
      | USER-01 | alice    | Alice | AUTHOR        |
      | USER-02 | bob      | Bob   | AUTHOR        |
      | USER-99 | admin    | Admin | ADMINISTRATOR |
    And 用戶 "USER-01" 有以下應用程式密碼：
      | uuid     | name     | app_id | created             |
      | UUID-001 | App One  | app-1  | 2026-01-01T10:00:00 |
      | UUID-002 | App Two  | app-2  | 2026-01-02T10:00:00 |

  # ========== 前置（狀態） ==========

  Rule: 前置（狀態）- requester_id 對應的用戶必須已認證

    Example: 匿名請求不得進入本服務
      When 系統對用戶 "USER-01" 列出應用程式密碼，requester_id 為空
      Then 操作失敗

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統對用戶 "NONEXIST" 列出應用程式密碼，requester_id 為 "USER-99"，requester_role 為 "ADMINISTRATOR"
      Then 操作失敗

  Rule: 前置（狀態）- 請求者必須為擁有者或 Administrator

    Example: 擁有者可列出自己的應用程式密碼
      When 系統對用戶 "USER-01" 列出應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 查詢結果應包含 2 組應用程式密碼

    Example: Administrator 可列出他人的應用程式密碼
      When 系統對用戶 "USER-01" 列出應用程式密碼，requester_id 為 "USER-99"，requester_role 為 "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果應包含 2 組應用程式密碼

    Example: 非擁有者且非 Administrator 時拒絕
      When 系統對用戶 "USER-01" 列出應用程式密碼，requester_id 為 "USER-02"，requester_role 為 "AUTHOR"
      Then 操作失敗

  # ========== 前置（參數） ==========

  Rule: 前置（參數）- user_id 為必填

    Example: 缺少 user_id 時操作失敗
      When 系統列出應用程式密碼，user_id 為空，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作失敗

  Rule: 前置（參數）- context 若提供必須為 view、edit、embed 其中之一

    Example: context 為 view 時回傳完整欄位
      When 系統對用戶 "USER-01" 列出應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，context 為 "view"
      Then 操作成功
      And 查詢結果應包含 2 組應用程式密碼
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "id"
      And 查詢結果中第 1 組應用程式密碼應包含欄位 "name"

    Example: context 為 embed 時操作成功
      When 系統對用戶 "USER-01" 列出應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，context 為 "embed"
      Then 操作成功
      And 查詢結果應包含 2 組應用程式密碼

  # ========== 後置（狀態） ==========

  Rule: 後置（狀態）- view/edit context 回傳完整欄位且不含密碼明文

    Example: 列出後每筆應包含 id、name 等欄位且不含 password
      When 系統對用戶 "USER-01" 列出應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 查詢結果中第 1 組應用程式密碼的 name 應為 "App One"
      And 查詢結果中第 2 組應用程式密碼的 name 應為 "App Two"
      And 查詢結果中第 1 組應用程式密碼不應包含欄位 "password"

  Rule: 後置（狀態）- 用戶無應用程式密碼時回傳空陣列

    Example: 無應用程式密碼的用戶列出為空
      When 系統對用戶 "USER-02" 列出應用程式密碼，requester_id 為 "USER-02"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 查詢結果應包含 0 組應用程式密碼
