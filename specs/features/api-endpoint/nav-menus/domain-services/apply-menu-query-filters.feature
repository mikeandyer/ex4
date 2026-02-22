Feature: ApplyMenuQueryFilters

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 無篩選條件時回傳所有導覽選單
      Given 系統中有以下導覽選單：
        | menuId   | name   | slug       |
        | MENU-001 | 主選單 | main-menu  |
        | MENU-002 | 次選單 | sub-menu   |
      When 系統對導覽選單集合套用查詢條件
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 指定 search 時依名稱進行關鍵字搜尋

    Example: 搜尋名稱關鍵字
      Given 系統中有以下導覽選單：
        | menuId   | name   | slug       |
        | MENU-001 | 主選單 | main-menu  |
        | MENU-002 | 次選單 | sub-menu   |
      When 系統對導覽選單集合套用查詢條件，search "主"
      Then 操作成功
      And 查詢結果應包含導覽選單 "MENU-001"
      And 查詢結果不應包含導覽選單 "MENU-002"

  Rule: 後置（狀態）- 指定 include 時結果僅包含指定 ID 的導覽選單

    Example: 篩選指定 ID 的導覽選單
      Given 系統中有以下導覽選單：
        | menuId   | name   | slug       |
        | MENU-001 | 主選單 | main-menu  |
        | MENU-002 | 次選單 | sub-menu   |
        | MENU-003 | 頁尾   | footer     |
      When 系統對導覽選單集合套用查詢條件，include ["MENU-001", "MENU-003"]
      Then 操作成功
      And 查詢結果應包含導覽選單 "MENU-001"
      And 查詢結果應包含導覽選單 "MENU-003"
      And 查詢結果不應包含導覽選單 "MENU-002"

  Rule: 後置（狀態）- 指定 exclude 時結果排除指定 ID 的導覽選單

    Example: 排除指定 ID 的導覽選單
      Given 系統中有以下導覽選單：
        | menuId   | name   | slug       |
        | MENU-001 | 主選單 | main-menu  |
        | MENU-002 | 次選單 | sub-menu   |
      When 系統對導覽選單集合套用查詢條件，exclude ["MENU-002"]
      Then 操作成功
      And 查詢結果應包含導覽選單 "MENU-001"
      And 查詢結果不應包含導覽選單 "MENU-002"

  Rule: 後置（狀態）- 指定 slug 時結果僅包含指定 slug 的導覽選單

    Example: 篩選指定 slug 的導覽選單
      Given 系統中有以下導覽選單：
        | menuId   | name   | slug       |
        | MENU-001 | 主選單 | main-menu  |
        | MENU-002 | 次選單 | sub-menu   |
      When 系統對導覽選單集合套用查詢條件，slug "main-menu"
      Then 操作成功
      And 查詢結果應包含導覽選單 "MENU-001"
      And 查詢結果不應包含導覽選單 "MENU-002"

  Rule: 後置（狀態）- 搜尋無結果時應回傳空陣列

    Example: 搜尋無結果時回傳空陣列
      Given 系統中有以下導覽選單：
        | menuId   | name   | slug       |
        | MENU-001 | 主選單 | main-menu  |
      When 系統對導覽選單集合套用查詢條件，search "不存在"
      Then 操作成功
      And 查詢結果應為空陣列
