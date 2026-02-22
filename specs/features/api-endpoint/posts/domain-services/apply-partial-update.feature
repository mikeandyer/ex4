Feature: ApplyPartialUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 文章必須存在

    Example: 文章不存在時操作失敗
      When 系統對文章 "POST-NONEXISTENT" 執行部分更新，title "New Title"
      Then 操作失敗
      And 錯誤訊息應為 "post not found"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位被更新，未提供的欄位保持原值

    Example: 部分更新 title 時僅 title 變更
      Given 系統中有文章 "POST-001"，作者 "Alice"，title "Old Title"，content "Old Content"
      When 系統對文章 "POST-001" 執行部分更新，title "New Title"
      Then 操作成功
      And 文章 "POST-001" 的 title 應為 "New Title"
      And 文章 "POST-001" 的 content 應為 "Old Content"

  Rule: 後置（狀態）- 系統自動建立一筆修訂版

    Example: 部分更新後應建立修訂版
      Given 系統中有文章 "POST-001"，作者 "Alice"，title "Original"
      When 系統對文章 "POST-001" 執行部分更新，title "Updated"
      Then 操作成功
      And 文章 "POST-001" 應有一筆修訂版

  Rule: 後置（狀態）- modified 時間戳自動更新為當前時間

    Example: 部分更新後 modified 應更新
      Given 系統中有文章 "POST-001"，作者 "Alice"，modified "2020-01-01T00:00:00"
      When 系統對文章 "POST-001" 執行部分更新，title "Updated"
      Then 操作成功
      And 文章 "POST-001" 的 modified 應已更新
