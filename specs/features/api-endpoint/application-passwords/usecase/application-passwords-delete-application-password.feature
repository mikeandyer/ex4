Feature: DeleteApplicationPasswordUseCase
  # UseCase: DeleteApplicationPasswordUseCase
  # Domain Service: delete-application-password

  Background:
    Given 系統中有以下用戶：
      | username | role          |
      | admin01  | ADMINISTRATOR |
    And 用戶 "admin01" 有以下應用程式密碼：
      | uuid     | name   |
      | UUID-001 | My App |

  Rule: DeleteApplicationPasswordUseCase 委派至 DeleteApplicationPasswordService

    Example: 傳入有效參數時委派至 Domain Service
      Given UseCase 參數：user_id "admin01"，uuid "UUID-001"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 delete-application-password
      Then 委派至 DeleteApplicationPasswordService，傳入相同參數
      And 回傳 Domain Service 的結果：{ deleted: true }

    Example: Domain Service 回傳錯誤時向上傳遞
      Given DeleteApplicationPasswordService 回傳錯誤
      And UseCase 參數：user_id "admin01"，uuid "UUID-001"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 delete-application-password
      Then 錯誤向上傳遞
