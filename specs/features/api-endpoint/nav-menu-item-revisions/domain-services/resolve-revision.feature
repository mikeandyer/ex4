Feature: ResolveRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 修訂版本必須存在且歸屬正確

    Example: 修訂版本不存在時操作失敗
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      When 系統查詢選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- 本服務無額外參數限制

    Example: 正確的 parentId 與 revisionId 時操作成功
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有修訂版本 "REV-001"，author "Alice"
      When 系統查詢選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-001"
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 回傳欄位應包含完整修訂版本資訊

    Example: 回傳完整欄位
      Given 系統中有選單項目 "MENUITEM-001"，title "首頁"
      And 選單項目 "MENUITEM-001" 有修訂版本 "REV-001"，author "Alice"
      When 系統查詢選單項目修訂版本，parentId "MENUITEM-001"，revisionId "REV-001"
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "author"
      And 查詢結果應包含欄位 "date"
      And 查詢結果應包含欄位 "date_gmt"
      And 查詢結果應包含欄位 "modified"
      And 查詢結果應包含欄位 "modified_gmt"
      And 查詢結果應包含欄位 "parent"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "guid"
      And 查詢結果應包含欄位 "title"
