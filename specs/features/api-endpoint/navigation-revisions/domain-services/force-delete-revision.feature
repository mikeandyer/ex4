Feature: ForceDeleteRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | EDITOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統永久刪除導航修訂版本，parentId "NAV-001"，revisionId "REV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- parentId 與 revisionId 為必填

    Example: 未提供 revisionId 時操作失敗
      Given 系統中有導航 "NAV-001"，status "publish"
      When 系統永久刪除導航修訂版本，parentId "NAV-001"，revisionId 未提供
      Then 操作失敗
      And 錯誤訊息應為 "revision_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 修訂版本應從資料庫中永久移除

    Example: 刪除後修訂版本不存在
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"
      When 系統永久刪除導航修訂版本，parentId "NAV-001"，revisionId "REV-001"
      Then 操作成功
      And 以 "REV-001" 查詢修訂版本應為資源不存在

  Rule: 後置（狀態）- 父導航的內容與其他修訂版本不受影響

    Example: 刪除修訂版本後父導航與其他修訂版本保持不變
      Given 系統中有導航 "NAV-001"，title "Main Menu"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"
      And 導航 "NAV-001" 有修訂版本 "REV-002"
      When 系統永久刪除導航修訂版本，parentId "NAV-001"，revisionId "REV-001"
      Then 操作成功
      And 導航 "NAV-001" 的 title 應為 "Main Menu"
      And 導航 "NAV-001" 的 status 應為 "publish"
      And 以 "REV-002" 查詢修訂版本應存在

  Rule: 後置（狀態）- 回傳被刪除修訂版本的 id 與 parent 資訊

    Example: 刪除後回傳修訂版本摘要
      Given 系統中有導航 "NAV-001"，status "publish"
      And 導航 "NAV-001" 有修訂版本 "REV-001"
      When 系統永久刪除導航修訂版本，parentId "NAV-001"，revisionId "REV-001"
      Then 操作成功
      And 查詢結果應包含 id
      And 查詢結果應包含 parent
