Feature: ResolveOrCreateFallbackNavigation

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 無參數限制時操作成功
      When 系統查詢或建立備用導覽選單，requesterId "Alice"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 若系統中有已發布的導覽選單應回傳最適合的一個且不產生寫入副作用

    Example: 已有已發布導覽選單時直接回傳
      Given 系統中有以下導覽選單（Navigation）：
        | navId   | title    | status  |
        | NAV-001 | 主要導覽 | publish |
        | NAV-002 | 次要導覽 | publish |
      When 系統查詢或建立備用導覽選單，requesterId "Alice"
      Then 操作成功
      And 查詢結果的 id 應已設定
      And 系統中的導覽選單數量應維持不變

  Rule: 後置（狀態）- 若系統中僅有 draft 狀態的導覽選單應自動建立一個新的已發布導覽選單

    Example: 僅有 draft 導覽選單時自動建立新的
      Given 系統中有以下導覽選單（Navigation）：
        | navId   | title    | status |
        | NAV-001 | 草稿導覽 | draft  |
      When 系統查詢或建立備用導覽選單，requesterId "Alice"
      Then 操作成功
      And 查詢結果的 id 應已設定
      And 系統中應有一個新建立的已發布導覽選單

  Rule: 後置（狀態）- 若系統中完全沒有導覽選單應自動建立一個新的已發布導覽選單

    Example: 無導覽選單時自動建立新的
      Given 系統中沒有任何導覽選單（Navigation）
      When 系統查詢或建立備用導覽選單，requesterId "Alice"
      Then 操作成功
      And 查詢結果的 id 應已設定
      And 系統中應有一個新建立的已發布導覽選單

  Rule: 後置（狀態）- 自動建立的導覽選單狀態應設為已發布

    Example: 自動建立的導覽選單為 publish 狀態
      Given 系統中沒有任何導覽選單（Navigation）
      When 系統查詢或建立備用導覽選單，requesterId "Alice"
      Then 操作成功
      And 新建立的導覽選單的 status 應為 "publish"

  Rule: 後置（狀態）- 回傳的結果應包含導覽選單的 id 欄位

    Example: 回傳結果包含 id
      Given 系統中有以下導覽選單（Navigation）：
        | navId   | title    | status  |
        | NAV-001 | 主要導覽 | publish |
      When 系統查詢或建立備用導覽選單，requesterId "Alice"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
