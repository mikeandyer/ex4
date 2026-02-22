Feature: SaveAutosaveRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |
      | Bob   | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父區塊必須存在

    Example: 父區塊不存在時操作失敗
      When 系統為區塊 "BLK-NONEXISTENT" 建立自動儲存，requesterId "Alice"，title "New Title"
      Then 操作失敗

  Rule: 前置（參數）- 不支援 excerpt 參數

    Example: 帶有 excerpt 參數時操作失敗
      Given 系統中有區塊 "BLK-001"，作者 "Alice"，status "draft"
      When 系統為區塊 "BLK-001" 建立自動儲存，requesterId "Alice"，title "New Title"，excerpt "Some excerpt"
      Then 操作失敗

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統為區塊 <parentBlockId> 建立自動儲存，requesterId <requesterId>
      Then 操作失敗

      Examples:
        | 缺少參數      | parentBlockId | requesterId |
        | parentBlockId |               | "Alice"     |
        | requesterId   | "BLK-001"     |             |

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 草稿路徑下作者直接更新父區塊本身

    Example: 草稿區塊作者自動儲存直接更新父區塊
      Given 系統中有區塊 "BLK-001"，作者 "Alice"，status "draft"，title "Original Title"，content "Original Content"
      When 系統為區塊 "BLK-001" 建立自動儲存，requesterId "Alice"，title "Updated Title"，content "Updated Content"
      Then 操作成功
      And 區塊 "BLK-001" 的 title 應為 "Updated Title"
      And 區塊 "BLK-001" 的 content 應為 "Updated Content"

  Rule: 後置（狀態）- 非草稿路徑下建立獨立的自動儲存修訂版本

    Example: 已發布區塊建立自動儲存修訂版本
      Given 系統中有區塊 "BLK-001"，作者 "Alice"，status "publish"，title "Published Title"，content "Published Content"
      When 系統為區塊 "BLK-001" 建立自動儲存，requesterId "Alice"，title "Draft Title"，content "Draft Content"
      Then 操作成功
      And 區塊 "BLK-001" 的 title 應為 "Published Title"
      And 區塊 "BLK-001" 應有自動儲存修訂版本
      And 區塊 "BLK-001" 自動儲存的 title rendered 應包含 "Draft Title"

  Rule: 後置（狀態）- Editor 對他人草稿區塊建立獨立的自動儲存修訂版本

    Example: Editor 對他人草稿區塊建立自動儲存修訂版本
      Given 系統中有區塊 "BLK-001"，作者 "Alice"，status "draft"，title "Original Title"
      When 系統為區塊 "BLK-001" 建立自動儲存，requesterId "Bob"，title "Editor Draft"
      Then 操作成功
      And 區塊 "BLK-001" 的 title 應為 "Original Title"
      And 區塊 "BLK-001" 應有自動儲存修訂版本

  Rule: 後置（狀態）- 內容相同時不建立新記錄

    Example: 提交內容與當前版本完全相同時回傳既有自動儲存
      Given 系統中有區塊 "BLK-001"，作者 "Alice"，status "publish"，title "Same Title"，content "Same Content"
      And 區塊 "BLK-001" 已有 "Alice" 的自動儲存，title "Same Title"，content "Same Content"
      When 系統為區塊 "BLK-001" 建立自動儲存，requesterId "Alice"，title "Same Title"，content "Same Content"
      Then 操作成功
      And 區塊 "BLK-001" 的自動儲存數量應為 1

  Rule: 後置（狀態）- 既有自動儲存且內容不同時覆蓋既有記錄

    Example: 覆蓋既有自動儲存
      Given 系統中有區塊 "BLK-001"，作者 "Alice"，status "publish"，title "Published Title"
      And 區塊 "BLK-001" 已有 "Alice" 的自動儲存，title "Old Draft"
      When 系統為區塊 "BLK-001" 建立自動儲存，requesterId "Alice"，title "New Draft"
      Then 操作成功
      And 區塊 "BLK-001" 的自動儲存數量應為 1
      And 區塊 "BLK-001" 自動儲存的 title rendered 應包含 "New Draft"

  Rule: 後置（狀態）- 每位用戶對每個區塊僅保留一份自動儲存

    Example: 每位用戶僅一份自動儲存
      Given 系統中有區塊 "BLK-001"，作者 "Alice"，status "publish"
      And 區塊 "BLK-001" 已有 "Alice" 的自動儲存，title "Alice Draft"
      And 區塊 "BLK-001" 已有 "Bob" 的自動儲存，title "Bob Draft"
      When 系統為區塊 "BLK-001" 建立自動儲存，requesterId "Alice"，title "Alice New Draft"
      Then 操作成功
      And 區塊 "BLK-001" "Alice" 的自動儲存數量應為 1
      And 區塊 "BLK-001" "Bob" 的自動儲存數量應為 1
