Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- title 為必填

    Example: 未提供 title 時操作失敗
      When 系統驗證建立頁面輸入，title 未提供
      Then 操作失敗
      And 錯誤訊息應為 "title is required"

  Rule: 前置（參數）- title 不得超過 200 字元

    Example: title 超過 200 字元時操作失敗
      When 系統驗證建立頁面輸入，title 為 201 字元的字串
      Then 操作失敗
      And 錯誤訊息應為 "title must not exceed 200 characters"

  Rule: 前置（參數）- status 為 future 時 date 為必填

    Example: future 狀態未提供 date 時操作失敗
      When 系統驗證建立頁面輸入，title "Scheduled Page"，status "future"
      Then 操作失敗
      And 錯誤訊息應為 "date is required for future status"

  Rule: 前置（參數）- parent 必須為存在的頁面 ID

    Example: parent 指向不存在的頁面時操作失敗
      When 系統驗證建立頁面輸入，title "Child Page"，parent "PAGE-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "parent page not found"

  Rule: 前置（參數）- template 必須為已註冊的佈景主題模板

    Example: 無效的模板名稱操作失敗
      When 系統驗證建立頁面輸入，title "Custom Page"，template "nonexistent-template"
      Then 操作失敗
      And 錯誤訊息應為 "invalid page template"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 提供有效參數時驗證通過

    Example: 提供有效 title 時驗證成功
      When 系統驗證建立頁面輸入，title "About Us"
      Then 操作成功

    Example: 提供有效 future 狀態與 date 時驗證成功
      When 系統驗證建立頁面輸入，title "Scheduled Page"，status "future"，date "2025-12-31T00:00:00"
      Then 操作成功
