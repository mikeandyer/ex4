Feature: DeleteAllApplicationPasswordsUseCase
  # UseCase: DeleteAllApplicationPasswordsUseCase
  # Domain Service: delete-all-application-passwords

  Background:
    Given 系統中有以下用戶：
      | username | role          |
      | admin01  | ADMINISTRATOR |

  Rule: DeleteAllApplicationPasswordsUseCase 委派至 DeleteAllApplicationPasswordsService

    Example: 傳入有效參數時委派至 Domain Service
      Given 用戶 "admin01" 有以下應用程式密碼：
        | uuid     | name    |
        | UUID-001 | App One |
        | UUID-002 | App Two |
      And UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 delete-all-application-passwords
      Then 委派至 DeleteAllApplicationPasswordsService，傳入相同參數
      And 回傳 Domain Service 的結果：{ deleted: true, count: N }

    Example: 用戶無應用程式密碼時仍成功（count 為 0）
      Given 用戶 "admin01" 無任何應用程式密碼
      And UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 delete-all-application-passwords
      Then 委派至 DeleteAllApplicationPasswordsService，傳入相同參數
      And 回傳 Domain Service 的結果：{ deleted: true, count: 0 }

    Example: Domain Service 回傳錯誤時向上傳遞
      Given DeleteAllApplicationPasswordsService 回傳錯誤
      And UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 delete-all-application-passwords
      Then 錯誤向上傳遞
