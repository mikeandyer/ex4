Feature: GetApplicationPassword

  Background:
    Given 系統中有以下用戶：
      | userId  | username | name  | role          |
      | USER-01 | alice    | Alice | AUTHOR        |
      | USER-02 | bob      | Bob   | AUTHOR        |
      | USER-99 | admin    | Admin | ADMINISTRATOR |
    And 用戶 "USER-01" 有以下應用程式密碼：
      | uuid     | name    | app_id | created             |
      | UUID-001 | My App  | app-1  | 2026-01-01T10:00:00 |

  # ========== 前置（狀態） ==========

  Rule: 前置（狀態）- requester_id 對應的用戶必須已認證

    Example: 匿名請求不得進入本服務
      When 系統對用戶 "USER-01" 取得應用程式密碼 "UUID-001"，requester_id 為空
      Then 操作失敗

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統對用戶 "NONEXIST" 取得應用程式密碼 "UUID-001"，requester_id 為 "USER-99"，requester_role 為 "ADMINISTRATOR"
      Then 操作失敗

  Rule: 前置（狀態）- 指定的應用程式密碼必須存在於該用戶下

    Example: 應用程式密碼不存在時操作失敗
      When 系統對用戶 "USER-01" 取得應用程式密碼 "UUID-NONEXIST"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作失敗

  Rule: 前置（狀態）- 請求者必須為擁有者或 Administrator

    Example: 擁有者可取得自己的應用程式密碼
      When 系統對用戶 "USER-01" 取得應用程式密碼 "UUID-001"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 查詢結果的 name 應為 "My App"

    Example: Administrator 可取得他人的應用程式密碼
      When 系統對用戶 "USER-01" 取得應用程式密碼 "UUID-001"，requester_id 為 "USER-99"，requester_role 為 "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 name 應為 "My App"

    Example: 非擁有者且非 Administrator 時拒絕
      When 系統對用戶 "USER-01" 取得應用程式密碼 "UUID-001"，requester_id 為 "USER-02"，requester_role 為 "AUTHOR"
      Then 操作失敗

  # ========== 前置（參數） ==========

  Rule: 前置（參數）- user_id 與 uuid 為必填

    Example: 缺少 user_id 時操作失敗
      When 系統取得應用程式密碼，user_id 為空，uuid 為 "UUID-001"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作失敗

    Example: 缺少 uuid 時操作失敗
      When 系統對用戶 "USER-01" 取得應用程式密碼，uuid 為空，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作失敗

  # ========== 後置（狀態） ==========

  Rule: 後置（狀態）- 唯讀操作應回傳正確欄位且不含密碼明文

    Example: 取得後回傳 id、appId、name、createdAt、lastUsed、lastIp
      When 系統對用戶 "USER-01" 取得應用程式密碼 "UUID-001"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "appId"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "createdAt"
      And 查詢結果應包含欄位 "lastUsed"
      And 查詢結果應包含欄位 "lastIp"
      And 查詢結果不應包含欄位 "password"
