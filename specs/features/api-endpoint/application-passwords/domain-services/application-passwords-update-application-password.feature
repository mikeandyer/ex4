Feature: UpdateApplicationPassword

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
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-001" 更新 name 為 "Updated App"，requester_id 為空
      Then 操作失敗

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統對用戶 "NONEXIST" 的應用程式密碼 "UUID-001" 更新 name 為 "Updated"，requester_id 為 "USER-99"，requester_role 為 "ADMINISTRATOR"
      Then 操作失敗

  Rule: 前置（狀態）- 指定的應用程式密碼必須存在於該用戶下

    Example: 應用程式密碼不存在時操作失敗
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-NONEXIST" 更新 name 為 "Updated"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作失敗

  Rule: 前置（狀態）- 請求者必須為擁有者或 Administrator

    Example: 擁有者可更新自己的應用程式密碼
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-001" 更新 name 為 "Renamed App"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "UUID-001" 的 name 應為 "Renamed App"

    Example: Administrator 可更新他人的應用程式密碼
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-001" 更新 name 為 "Admin Renamed"，requester_id 為 "USER-99"，requester_role 為 "ADMINISTRATOR"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "UUID-001" 的 name 應為 "Admin Renamed"

    Example: 非擁有者且非 Administrator 時拒絕
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-001" 更新 name 為 "Hacked"，requester_id 為 "USER-02"，requester_role 為 "AUTHOR"
      Then 操作失敗

  # ========== 前置（參數） ==========

  Rule: 前置（參數）- user_id 與 uuid 為必填

    Example: 缺少 user_id 時操作失敗
      When 系統更新應用程式密碼，user_id 為空，uuid 為 "UUID-001"，name 為 "Updated"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作失敗

    Example: 缺少 uuid 時操作失敗
      When 系統對用戶 "USER-01" 更新應用程式密碼，uuid 為空，name 為 "Updated"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作失敗

  Rule: 前置（參數）- name 若提供至少 1 個字元

    Example: name 為空時操作失敗
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-001" 更新 name 為空，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作失敗

  Rule: 前置（參數）- app_id 為不可變更欄位

    Example: 傳入 app_id 時系統應忽略
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-001" 更新 name 為 "New Name"，app_id 為 "ignored-id"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "UUID-001" 的 app_id 應為 "app-1"

  # ========== 後置（狀態） ==========

  Rule: 後置（狀態）- name 欄位應更新為新值

    Example: 更新後 name 應變更
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-001" 更新 name 為 "Updated Name"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "UUID-001" 的 name 應為 "Updated Name"

  Rule: 後置（狀態）- 其他欄位應保持不變

    Example: 更新 name 後其他欄位不變
      When 系統對用戶 "USER-01" 的應用程式密碼 "UUID-001" 更新 name 為 "Only Name Changed"，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "UUID-001" 的 uuid 應為 "UUID-001"
      And 用戶 "USER-01" 的應用程式密碼 "UUID-001" 的 app_id 應為 "app-1"
      And 用戶 "USER-01" 的應用程式密碼 "UUID-001" 的 created 應為 "2026-01-01T10:00:00"
