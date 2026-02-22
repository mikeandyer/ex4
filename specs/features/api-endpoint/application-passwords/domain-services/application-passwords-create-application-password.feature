Feature: CreateApplicationPassword

  Background:
    Given 系統中有以下用戶：
      | userId  | username | name  | role          |
      | USER-01 | alice    | Alice | AUTHOR        |
      | USER-02 | bob      | Bob   | AUTHOR        |
      | USER-99 | admin    | Admin | ADMINISTRATOR |

  # ========== 前置（狀態） ==========

  Rule: 前置（狀態）- requester_id 對應的用戶必須已認證

    Example: 匿名請求不得進入本服務
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為空，name 為 "My App"
      Then 操作失敗

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統對用戶 "NONEXIST" 建立應用程式密碼，requester_id 為 "USER-99"，requester_role 為 "ADMINISTRATOR"，name 為 "My App"
      Then 操作失敗

  Rule: 前置（狀態）- 請求者必須為擁有者或 Administrator

    Example: 擁有者可為自己建立
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "My App"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼應包含 name 為 "My App" 的記錄

    Example: Administrator 可為他人建立
      When 系統對用戶 "USER-02" 建立應用程式密碼，requester_id 為 "USER-99"，requester_role 為 "ADMINISTRATOR"，name 為 "Admin Created App"
      Then 操作成功
      And 用戶 "USER-02" 的應用程式密碼應包含 name 為 "Admin Created App" 的記錄

    Example: 非擁有者且非 Administrator 時拒絕
      When 系統對用戶 "USER-02" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "My App"
      Then 操作失敗

  # ========== 前置（參數） ==========

  Rule: 前置（參數）- name 為必填且至少 1 個字元

    Example: 未提供 name 時操作失敗
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為空
      Then 操作失敗

    Example: name 全為空白字元時操作失敗
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "   "
      Then 操作失敗

  Rule: 前置（參數）- app_id 若提供必須為 UUID 格式

    Example: app_id 格式無效時操作失敗
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "My App"，app_id 為 "invalid"
      Then 操作失敗

  # ========== 後置（狀態） ==========

  Rule: 後置（狀態）- 新的 ApplicationPassword 記錄應建立並持久化

    Example: 建立後應用程式密碼應存在於目標用戶
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "My App"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼應包含 name 為 "My App" 的記錄

    Example: 建立後 uuid 應由系統自動產生
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "Auto UUID App"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "name:Auto UUID App" 的 uuid 應不為空

    Example: 建立後 created 應設為當前時間
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "Created App"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "name:Created App" 的 created 應不為空

    Example: 建立後 last_used 與 last_ip 應為 null
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "Fresh App"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "name:Fresh App" 的 last_used 應為 null
      And 用戶 "USER-01" 的應用程式密碼 "name:Fresh App" 的 last_ip 應為 null

  Rule: 後置（狀態）- 指定 app_id 時應使用該值

    Example: 建立時指定 app_id 應持久化
      When 系統對用戶 "USER-01" 建立應用程式密碼，requester_id 為 "USER-01"，requester_role 為 "AUTHOR"，name 為 "Custom App"，app_id 為 "550e8400-e29b-41d4-a716-446655440000"
      Then 操作成功
      And 用戶 "USER-01" 的應用程式密碼 "name:Custom App" 的 app_id 應為 "550e8400-e29b-41d4-a716-446655440000"
