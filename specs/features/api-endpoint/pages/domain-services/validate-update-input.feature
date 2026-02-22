Feature: ValidateUpdateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統驗證更新頁面輸入，pageId "PAGE-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（參數）- parent 不可設為頁面自身的 ID

    Example: 頁面不可為自身的父頁面
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統驗證更新頁面輸入，pageId "PAGE-001"，parent "PAGE-001"
      Then 操作失敗
      And 錯誤訊息應為 "page cannot be its own parent"

  Rule: 前置（參數）- parent 若指向不存在的頁面則操作失敗

    Example: 父頁面不存在時操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統驗證更新頁面輸入，pageId "PAGE-001"，parent "PAGE-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "parent page not found"

  Rule: 前置（參數）- template 必須為已註冊的佈景主題模板

    Example: 無效的模板名稱操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統驗證更新頁面輸入，pageId "PAGE-001"，template "nonexistent-template"
      Then 操作失敗
      And 錯誤訊息應為 "invalid page template"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 提供有效參數時驗證通過

    Example: 有效的更新參數驗證成功
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      And 系統中有頁面 "PAGE-002"，作者 "Alice"，title "Parent"
      When 系統驗證更新頁面輸入，pageId "PAGE-001"，parent "PAGE-002"
      Then 操作成功
