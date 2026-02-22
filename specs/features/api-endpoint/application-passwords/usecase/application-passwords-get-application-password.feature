Feature: GetApplicationPasswordUseCase
  # UseCase: GetApplicationPasswordUseCase
  # Domain Service: get-application-password

  Background:
    Given 系統中有以下用戶：
      | username | role          |
      | admin01  | ADMINISTRATOR |
    And 用戶 "admin01" 有以下應用程式密碼：
      | uuid     | name   |
      | UUID-001 | My App |

  Rule: GetApplicationPasswordUseCase 委派至 GetApplicationPasswordService

    Example: 傳入有效參數時委派至 Domain Service
      Given UseCase 參數：user_id "admin01"，uuid "UUID-001"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 get-application-password
      Then 委派至 GetApplicationPasswordService，傳入相同參數
      And 回傳 Domain Service 的結果（不含 password 明文）

    Example: Domain Service 回傳錯誤時向上傳遞
      Given GetApplicationPasswordService 回傳錯誤
      And UseCase 參數：user_id "admin01"，uuid "UUID-001"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 get-application-password
      Then 錯誤向上傳遞
