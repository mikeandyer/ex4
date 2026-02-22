Feature: ValidateUpdateInput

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

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統驗證更新文章 "POST-NONEXISTENT" 的輸入，format "gallery"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  Rule: 前置（參數）- format 必須為有效枚舉值

    Example: 無效的 format 值時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的輸入，format "invalid"
      Then 操作失敗
      And 錯誤訊息應為 "invalid post format"

  Rule: 前置（參數）- categories 陣列中每個 term ID 必須存在

    Example: 無效的 category ID 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的輸入，categories ["INVALID-CAT"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid term id"

  Rule: 前置（參數）- tags 陣列中每個 term ID 必須存在

    Example: 無效的 tag ID 時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的輸入，tags ["INVALID-TAG"]
      Then 操作失敗
      And 錯誤訊息應為 "invalid term id"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 有效輸入驗證通過時操作成功

    Example: 有效輸入驗證成功
      Given 系統中有文章 "POST-001"，作者 "Alice"
      When 系統驗證更新文章 "POST-001" 的輸入，format "gallery"
      Then 操作成功
