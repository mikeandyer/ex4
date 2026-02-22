Feature: InsertBlockRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- title 為必要寫入欄位

    Example: 未提供 title 時無法建立區塊記錄
      When 系統建立區塊記錄，requesterId "Alice"，title 為空
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- type 應固定為 "wp_block"

    Example: 區塊記錄的 type 為 wp_block
      When 系統建立區塊記錄，requesterId "Alice"，title "My Reusable Block"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 type 應為 "wp_block"

  Rule: 後置（狀態）- status 未指定時應預設為 "draft"

    Example: 未指定 status 時預設為 draft
      When 系統建立區塊記錄，requesterId "Alice"，title "My Reusable Block"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 status 應為 "draft"

  Rule: 後置（狀態）- author 應預設為當前用戶

    Example: author 自動設為請求者
      When 系統建立區塊記錄，requesterId "Alice"，title "My Reusable Block"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 author 應為 "Alice"

  Rule: 後置（狀態）- 指定 content 時區塊應儲存 block markup 內容

    Example: 指定 content 時正確儲存
      When 系統建立區塊記錄，requesterId "Alice"，title "My Block"，content "<!-- wp:paragraph --><p>Hello</p><!-- /wp:paragraph -->"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 content.raw 應為 "<!-- wp:paragraph --><p>Hello</p><!-- /wp:paragraph -->"

  Rule: 後置（狀態）- 未指定 content 時 content 應為空

    Example: 未指定 content 時為空
      When 系統建立區塊記錄，requesterId "Alice"，title "Empty Block"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 content.raw 應為 ""

  Rule: 後置（狀態）- 指定 password 時區塊的 content.protected 應為 true

    Example: 設定密碼保護
      When 系統建立區塊記錄，requesterId "Alice"，title "Protected Block"，password "secret123"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 content.protected 應為 true

  Rule: 後置（狀態）- 指定 date 與 status=future 時區塊應記錄排程日期

    Example: 排程發布區塊
      When 系統建立區塊記錄，requesterId "Alice"，title "Scheduled Block"，status "future"，date "2099-12-31T23:59:59"
      Then 操作成功
      And 區塊 "BLOCK-001" 的 status 應為 "future"
      And 區塊 "BLOCK-001" 的 date 應為 "2099-12-31T23:59:59"

  Rule: 後置（狀態）- 指定 meta 時區塊應設定對應的自訂中繼資料

    Example: 設定自訂中繼資料
      When 系統建立區塊記錄，requesterId "Alice"，title "Block With Meta"，meta：
        | key        | value    |
        | custom_key | custom_value |
      Then 操作成功
      And 區塊 "BLOCK-001" 的 meta "custom_key" 應為 "custom_value"
