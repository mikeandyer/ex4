Feature: ValidateUrlInput

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- url 為必填

    Example: 未提供 url 時操作失敗
      When 系統驗證網址輸入，url 未提供
      Then 操作失敗
      And 錯誤訊息應為 "url is required"

  Rule: 前置（參數）- url 不得為空字串

    Example: url 為空字串時操作失敗
      When 系統驗證網址輸入，url ""
      Then 操作失敗
      And 錯誤訊息應為 "url is required"

  Rule: 前置（參數）- url 必須為合法的 URL 格式

    Example: url 為無效格式時操作失敗
      When 系統驗證網址輸入，url "not-a-valid-url"
      Then 操作失敗
      And 錯誤訊息應為 "invalid url format"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法 URL 驗證通過

    Example: 合法 URL 驗證成功
      When 系統驗證網址輸入，url "https://example.com"
      Then 操作成功
