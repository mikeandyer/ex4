Feature: SaveAutosaveRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父文章必須存在

    Example: 父文章不存在時操作失敗
      When 系統為文章 "POST-NONEXISTENT" 建立自動儲存，requesterId "Alice"，title "Draft"
      Then 操作失敗

  Rule: 前置（參數）- title、content、excerpt 至少需提供其中之一

    Example: 未提供任何內容時操作失敗
      Given 系統中有文章 "POST-001"，作者 "Alice"，title "Original"
      When 系統為文章 "POST-001" 建立自動儲存，requesterId "Alice"
      Then 操作失敗

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 無既有自動儲存時應建立新的自動儲存修訂版本

    Example: 首次自動儲存建立新記錄
      Given 系統中有文章 "POST-001"，作者 "Alice"，title "Original"
      When 系統為文章 "POST-001" 建立自動儲存，requesterId "Alice"，title "Autosaved Title"
      Then 操作成功
      And 查詢結果的 parent 應為 "POST-001"
      And 查詢結果的 title 應包含 "Autosaved Title"

  Rule: 後置（狀態）- 已有自動儲存時應覆蓋既有的自動儲存記錄

    Example: 第二次自動儲存覆蓋既有記錄
      Given 系統中有文章 "POST-001"，作者 "Alice"，title "Original"
      And 用戶 "Alice" 對文章 "POST-001" 已有自動儲存，title "First Autosave"
      When 系統為文章 "POST-001" 建立自動儲存，requesterId "Alice"，title "Second Autosave"
      Then 操作成功
      And 查詢結果的 title 應包含 "Second Autosave"

  Rule: 後置（狀態）- 自動儲存的 author 應設為請求者 ID

    Example: 自動儲存作者為請求者
      Given 系統中有文章 "POST-001"，作者 "Alice"，title "Original"
      When 系統為文章 "POST-001" 建立自動儲存，requesterId "Bob"，title "Editor Draft"
      Then 操作成功
      And 查詢結果的 author 應為 "Bob"

  Rule: 後置（狀態）- 父文章的已發布內容不受影響

    Example: 自動儲存不改變父文章標題
      Given 系統中有文章 "POST-001"，作者 "Alice"，title "Published Title"，status "publish"
      When 系統為文章 "POST-001" 建立自動儲存，requesterId "Alice"，title "Autosaved Title"
      Then 操作成功
      And 文章 "POST-001" 的 title 應為 "Published Title"
      And 文章 "POST-001" 的 status 應為 "publish"
