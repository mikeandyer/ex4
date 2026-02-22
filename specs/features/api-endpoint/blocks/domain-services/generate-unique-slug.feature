Feature: GenerateUniqueSlug

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 區塊必須存在

    Example: 區塊不存在時操作失敗
      When 系統為區塊 "BLOCK-NONEXISTENT" 生成唯一 slug，title "Hello World"
      Then 操作失敗
      And 錯誤訊息應為 "block not found"

  Rule: 前置（參數）- title 為生成 slug 的必要來源

    Example: 未提供 title 且未提供 slug 時操作失敗
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統為區塊 "BLOCK-001" 生成唯一 slug，title 為空
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 未提供 slug 時系統應從 title 自動生成 slug

    Example: 從 title 自動生成 slug
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Auto Slug Block"
      When 系統為區塊 "BLOCK-001" 生成唯一 slug，title "Auto Slug Block"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 slug 應為 "auto-slug-block"

  Rule: 後置（狀態）- 提供自訂 slug 時區塊的 slug 應為指定值

    Example: 自訂 slug 應正確寫入
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統為區塊 "BLOCK-001" 生成唯一 slug，title "Custom Block"，slug "my-custom-slug"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 slug 應為 "my-custom-slug"

  Rule: 後置（狀態）- 自動生成的 slug 與現有區塊碰撞時應加上 -2 後綴

    Example: slug 碰撞時自動加 -2 後綴
      Given 系統中有區塊 "BLOCK-EXISTING"，slug "hello-world"
      And 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Hello World"
      When 系統為區塊 "BLOCK-001" 生成唯一 slug，title "Hello World"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 slug 應為 "hello-world-2"

  Rule: 後置（狀態）- 自訂 slug 與現有區塊碰撞時應加上 -2 後綴

    Example: 自訂 slug 碰撞時自動加 -2 後綴
      Given 系統中有區塊 "BLOCK-EXISTING"，slug "my-slug"
      And 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統為區塊 "BLOCK-001" 生成唯一 slug，title "Block"，slug "my-slug"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 slug 應為 "my-slug-2"

  Rule: 後置（狀態）- 生成的 slug 不得為空

    Example: 生成的 slug 不為空
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Valid Title"
      When 系統為區塊 "BLOCK-001" 生成唯一 slug，title "Valid Title"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 slug 不為空
