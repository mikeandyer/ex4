Feature: ApplyRevisionQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統對區塊修訂版本套用查詢篩選，parentBlockId <parentBlockId>
      Then 操作失敗

      Examples:
        | 缺少參數      | parentBlockId |
        | parentBlockId |               |

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 結果僅包含屬於指定父區塊的修訂版本

    Example: 僅回傳指定父區塊的修訂版本
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title          |
        | REV-1 | Revision One   |
        | REV-2 | Revision Two   |
      And 系統中有區塊 "BLK-002"，作者 "Alice"
      And 區塊 "BLK-002" 有以下修訂版本：
        | id    | title            |
        | REV-3 | Other Block Rev  |
      When 系統對區塊修訂版本套用查詢篩選，parentBlockId "BLK-001"
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本
      And 查詢結果應包含修訂版本 "REV-1"
      And 查詢結果應包含修訂版本 "REV-2"

  Rule: 後置（狀態）- 指定 include 時結果僅包含指定 ID 的修訂版本

    Example: 指定 include 篩選特定修訂版本
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title          |
        | REV-1 | Revision One   |
        | REV-2 | Revision Two   |
        | REV-3 | Revision Three |
      When 系統對區塊修訂版本套用查詢篩選，parentBlockId "BLK-001"，include "REV-1,REV-3"
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本
      And 查詢結果應包含修訂版本 "REV-1"
      And 查詢結果應包含修訂版本 "REV-3"

  Rule: 後置（狀態）- 指定 exclude 時結果排除指定 ID 的修訂版本

    Example: 指定 exclude 排除特定修訂版本
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title          |
        | REV-1 | Revision One   |
        | REV-2 | Revision Two   |
        | REV-3 | Revision Three |
      When 系統對區塊修訂版本套用查詢篩選，parentBlockId "BLK-001"，exclude "REV-2"
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本
      And 查詢結果應包含修訂版本 "REV-1"
      And 查詢結果應包含修訂版本 "REV-3"

  Rule: 後置（狀態）- 指定 search 時對標題與內容進行全文搜尋

    Example: 搜尋關鍵字匹配標題
      Given 系統中有區塊 "BLK-001"，作者 "Alice"
      And 區塊 "BLK-001" 有以下修訂版本：
        | id    | title          | content               |
        | REV-1 | Gallery Update | <!-- wp:paragraph --> |
        | REV-2 | Minor Fix      | <!-- wp:gallery -->   |
      When 系統對區塊修訂版本套用查詢篩選，parentBlockId "BLK-001"，search "Gallery"
      Then 操作成功
      And 查詢結果應包含 2 筆修訂版本
      And 查詢結果應包含修訂版本 "REV-1"
      And 查詢結果應包含修訂版本 "REV-2"
