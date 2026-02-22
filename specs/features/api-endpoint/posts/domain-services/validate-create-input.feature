Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
    And 系統中有以下分類：
      | id     | name | slug |
      | CAT-01 | 技術 | tech |
    And 系統中有以下標籤：
      | id     | name   | slug   |
      | TAG-01 | NextJS | nextjs |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- title 為必填

    Example: 未提供 title 時操作失敗
      When 系統驗證建立文章輸入，title 未提供
      Then 操作失敗
      And 錯誤訊息應為 "title is required"

  Rule: 前置（參數）- title 不得超過 200 字元

    Example: title 超過 200 字元時操作失敗
      When 系統驗證建立文章輸入，title 為 201 個字的字串
      Then 操作失敗
      And 錯誤訊息應為 "title must not exceed 200 characters"

  Rule: 前置（參數）- format 必須為有效 enum

    Example: 無效的 format 值時操作失敗
      When 系統驗證建立文章輸入，title "Test"，format "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid post format"

  Rule: 前置（參數）- categories 陣列中每個 term ID 必須存在

    Example: 無效的 category ID 時操作失敗
      When 系統驗證建立文章輸入，title "Test"，categories ["INVALID-CAT"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid term id"

  Rule: 前置（參數）- tags 陣列中每個 term ID 必須存在

    Example: 無效的 tag ID 時操作失敗
      When 系統驗證建立文章輸入，title "Test"，tags ["INVALID-TAG"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid term id"

  Rule: 前置（參數）- status 為 future 時 date 為必填

    Example: 建立排程文章未提供 date 時操作失敗
      When 系統驗證建立文章輸入，title "Future Post"，status "future"，date 未提供
      Then 操作失敗
      And 錯誤訊息應為 "date is required for future status"

  Rule: 前置（參數）- password 與 sticky 互斥

    Example: password 與 sticky 同時設定時操作失敗
      When 系統驗證建立文章輸入，title "Test"，password "secret"，sticky true
      Then 操作失敗
      And 錯誤訊息應為 "password and sticky are mutually exclusive"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 有效輸入驗證通過時操作成功

    Example: 有效輸入驗證成功
      When 系統驗證建立文章輸入，title "Valid Post"，format "standard"
      Then 操作成功
