Feature: GenerateUniqueSlug

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 頁面必須存在

    Example: 頁面不存在時操作失敗
      When 系統為頁面 "PAGE-NONEXISTENT" 生成唯一 slug，title "Hello World"
      Then 操作失敗
      And 錯誤訊息應為 "page not found"

  Rule: 前置（參數）- title 用於自動生成 slug

    Example: 提供 title 時可自動生成 slug
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統為頁面 "PAGE-001" 生成唯一 slug，title "About Us"
      Then 操作成功
      And 頁面 "PAGE-001" 的 slug 應為 "about-us"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 未提供 slug 時系統應從 title 自動生成 slug

    Example: 從 title 自動生成 slug
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "Contact Page"
      When 系統為頁面 "PAGE-001" 生成唯一 slug，title "Contact Page"
      Then 操作成功
      And 頁面 "PAGE-001" 的 slug 應為 "contact-page"

  Rule: 後置（狀態）- 提供自訂 slug 時頁面的 slug 應為指定值

    Example: 自訂 slug 應正確寫入
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"
      When 系統為頁面 "PAGE-001" 生成唯一 slug，title "Custom Page"，slug "my-custom-slug"
      Then 操作成功
      And 頁面 "PAGE-001" 的 slug 應為 "my-custom-slug"

  Rule: 後置（狀態）- 自動生成的 slug 與現有頁面碰撞時應加上 -2 後綴

    Example: slug 碰撞時自動加 -2 後綴
      Given 系統中有頁面 "PAGE-EXISTING"，slug "about-us"
      And 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"
      When 系統為頁面 "PAGE-001" 生成唯一 slug，title "About Us"
      Then 操作成功
      And 頁面 "PAGE-001" 的 slug 應為 "about-us-2"

  Rule: 後置（狀態）- 自訂 slug 與現有頁面碰撞時應加上 -2 後綴

    Example: 自訂 slug 碰撞時自動加 -2 後綴
      Given 系統中有頁面 "PAGE-EXISTING"，slug "my-slug"
      And 系統中有頁面 "PAGE-001"，作者 "Alice"
      When 系統為頁面 "PAGE-001" 生成唯一 slug，title "Page"，slug "my-slug"
      Then 操作成功
      And 頁面 "PAGE-001" 的 slug 應為 "my-slug-2"

  Rule: 後置（狀態）- 生成的 slug 不得為空

    Example: 生成的 slug 不為空
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "Valid Title"
      When 系統為頁面 "PAGE-001" 生成唯一 slug，title "Valid Title"
      Then 操作成功
      And 頁面 "PAGE-001" 的 slug 不為空
