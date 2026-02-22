Feature: ApplyPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 區塊必須存在

    Example: 區塊不存在時操作失敗
      When 系統對區塊 "BLOCK-NONEXISTENT" 執行部分更新，title "New Title"
      Then 操作失敗

  Rule: 前置（參數）- blockId 為必要參數

    Example: 未指定 blockId 時操作失敗
      When 系統對區塊 "" 執行部分更新，title "New Title"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新未提供的欄位保持原值

    Example: 僅更新 title 時 content 保持不變
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Original Title"，content "Original Content"
      When 系統對區塊 "BLOCK-001" 執行部分更新，title "New Title"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 title 應為 "New Title"
      And 區塊 "BLOCK-001" 的 content.raw 應為 "Original Content"

  Rule: 後置（狀態）- modified 時間戳自動更新為當前時間

    Example: 更新後 modified 時間戳自動更新
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Original Title"
      When 系統對區塊 "BLOCK-001" 執行部分更新，title "Updated Title"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 modified 應不為空

  Rule: 後置（狀態）- 指定 title 時區塊標題應更新為指定值

    Example: 更新區塊標題
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，title "Old Title"
      When 系統對區塊 "BLOCK-001" 執行部分更新，title "New Block Title"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 title 應為 "New Block Title"

  Rule: 後置（狀態）- 指定 content 時區塊內容應更新為指定值

    Example: 更新區塊內容
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，content "Old Content"
      When 系統對區塊 "BLOCK-001" 執行部分更新，content "<!-- wp:paragraph --><p>New</p><!-- /wp:paragraph -->"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 content.raw 應為 "<!-- wp:paragraph --><p>New</p><!-- /wp:paragraph -->"

  Rule: 後置（狀態）- 指定 slug 時區塊的 slug 應更新為指定值

    Example: 更新 slug 且無碰撞
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，slug "old-slug"
      When 系統對區塊 "BLOCK-001" 執行部分更新，slug "new-slug"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 slug 應為 "new-slug"

    Example: 更新 slug 碰撞時自動加 -2 後綴
      Given 系統中有區塊 "BLOCK-EXISTING"，slug "taken-slug"
      And 系統中有區塊 "BLOCK-001"，作者 "Alice"，slug "old-slug"
      When 系統對區塊 "BLOCK-001" 執行部分更新，slug "taken-slug"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 slug 應為 "taken-slug-2"

  Rule: 後置（狀態）- 指定 status 時區塊狀態應更新為指定值

    Example: 從 draft 更新為 publish
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，status "draft"
      When 系統對區塊 "BLOCK-001" 執行部分更新，status "publish"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- 指定 password 時區塊應設定密碼保護

    Example: 設定密碼保護
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"
      When 系統對區塊 "BLOCK-001" 執行部分更新，password "secret123"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 content.protected 應為 true

  Rule: 後置（狀態）- 指定 password 為空字串時應移除密碼保護

    Example: 移除密碼保護
      Given 系統中有區塊 "BLOCK-001"，作者 "Alice"，password "secret123"
      When 系統對區塊 "BLOCK-001" 執行部分更新，password ""
      Then 操作成功
      And 區塊 "BLOCK-001" 的 content.protected 應為 false
