Feature: CreateApplicationPasswordUseCase
  # UseCase: CreateApplicationPasswordUseCase
  # Domain Service: create-application-password

  Background:
    Given 系統中有以下用戶：
      | username | role          |
      | admin01  | ADMINISTRATOR |

  Rule: CreateApplicationPasswordUseCase 委派至 CreateApplicationPasswordService

    Example: 傳入必填參數時委派至 Domain Service
      Given UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"，name "My App"
      When UseCase 執行 create-application-password
      Then 委派至 CreateApplicationPasswordService，傳入相同參數
      And 回傳 Domain Service 的結果（含 password 明文，僅此次）

    Example: 支援選填的 app_id 參數
      Given UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"，name "My App"，app_id "550e8400-e29b-41d4-a716-446655440000"
      When UseCase 執行 create-application-password
      Then 委派至 CreateApplicationPasswordService，傳入相同參數（含 app_id）
      And 回傳 Domain Service 的結果

    Example: Domain Service 回傳錯誤時向上傳遞
      Given CreateApplicationPasswordService 回傳錯誤
      And UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"，name "My App"
      When UseCase 執行 create-application-password
      Then 錯誤向上傳遞
