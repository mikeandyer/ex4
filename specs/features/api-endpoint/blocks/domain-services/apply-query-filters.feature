Feature: ApplyQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- visibleStatuses 為必要參數

    Example: 未提供 visibleStatuses 時操作失敗
      When 系統對區塊集合套用查詢條件，visibleStatuses 為空
      Then 操作失敗

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 預設僅回傳 PUBLISH 狀態的區塊

    Example: 預設僅回傳 publish 區塊
      Given 系統中有以下區塊：
        | id        | title       | status  | author |
        | BLOCK-001 | Published   | publish | Alice  |
        | BLOCK-002 | Draft Block | draft   | Alice  |
      When 系統對區塊集合套用查詢條件，visibleStatuses "publish"
      Then 操作成功
      And 查詢結果應包含 "BLOCK-001"
      And 查詢結果不應包含 "BLOCK-002"

  Rule: 後置（狀態）- 指定 status 時結果僅包含該狀態的區塊

    Example: 篩選 draft 狀態區塊
      Given 系統中有以下區塊：
        | id        | title       | status  | author |
        | BLOCK-001 | Published   | publish | Alice  |
        | BLOCK-002 | Draft Block | draft   | Alice  |
      When 系統對區塊集合套用查詢條件，visibleStatuses "draft"，status "draft"
      Then 操作成功
      And 查詢結果應包含 "BLOCK-002"
      And 查詢結果不應包含 "BLOCK-001"

  Rule: 後置（狀態）- 指定 search 時對區塊標題與內容進行全文搜尋

    Example: 搜尋區塊標題
      Given 系統中有以下區塊：
        | id        | title         | status  | author |
        | BLOCK-001 | Hero Section  | publish | Alice  |
        | BLOCK-002 | Footer Layout | publish | Alice  |
      When 系統對區塊集合套用查詢條件，visibleStatuses "publish"，search "Hero"
      Then 操作成功
      And 查詢結果應包含 "BLOCK-001"
      And 查詢結果不應包含 "BLOCK-002"

  Rule: 後置（狀態）- 搜尋無結果時回傳空陣列

    Example: 搜尋無匹配結果
      Given 系統中有以下區塊：
        | id        | title        | status  | author |
        | BLOCK-001 | Hero Section | publish | Alice  |
      When 系統對區塊集合套用查詢條件，visibleStatuses "publish"，search "Nonexistent"
      Then 操作成功
      And 查詢結果應為空陣列
