Feature: ListApplicationPasswordsUseCase
  # UseCase: ListApplicationPasswordsUseCase
  # Domain Service: list-application-passwords

  Background:
    Given 系統中有以下用戶：
      | username | role          |
      | admin01  | ADMINISTRATOR |

  Rule: ListApplicationPasswordsUseCase 委派至 ListApplicationPasswordsService

    Example: 傳入有效參數時委派至 Domain Service
      Given UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 list-application-passwords
      Then 委派至 ListApplicationPasswordsService，傳入相同參數
      And 回傳 Domain Service 的結果

    Example: 支援選填的 context 參數
      Given UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"，context "edit"
      When UseCase 執行 list-application-passwords
      Then 委派至 ListApplicationPasswordsService，傳入相同參數（含 context）
      And 回傳 Domain Service 的結果

    Example: Domain Service 回傳錯誤時向上傳遞
      Given ListApplicationPasswordsService 回傳錯誤
      And UseCase 參數：user_id "admin01"，requester_id "admin01"，requester_role "ADMINISTRATOR"
      When UseCase 執行 list-application-passwords
      Then 錯誤向上傳遞
