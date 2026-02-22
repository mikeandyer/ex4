Feature: ForceDeleteRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統永久刪除頁面修訂版本，parentId "PAGE-001"，revisionId "REV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- parentId 與 revisionId 為必填

    Example: 未提供 revisionId 時操作失敗
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      When 系統永久刪除頁面修訂版本，parentId "PAGE-001"，revisionId 未提供
      Then 操作失敗
      And 錯誤訊息應為 "revision_id is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 修訂版本應從資料庫中永久移除

    Example: 刪除後修訂版本不存在
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"
      When 系統永久刪除頁面修訂版本，parentId "PAGE-001"，revisionId "REV-001"
      Then 操作成功
      And 以 "REV-001" 查詢修訂版本應為資源不存在

  Rule: 後置（狀態）- 修訂版本關聯的中繼資料一併刪除

    Example: 刪除修訂版本及其中繼資料
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"，含中繼資料
      When 系統永久刪除頁面修訂版本，parentId "PAGE-001"，revisionId "REV-001"
      Then 操作成功
      And 修訂版本 "REV-001" 的中繼資料應一併移除

  Rule: 後置（狀態）- 父頁面的內容與其他修訂版本不受影響

    Example: 刪除修訂版本後父頁面與其他修訂版本保持不變
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，title "About Us"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"
      And 頁面 "PAGE-001" 有修訂版本 "REV-002"
      When 系統永久刪除頁面修訂版本，parentId "PAGE-001"，revisionId "REV-001"
      Then 操作成功
      And 頁面 "PAGE-001" 的 title 應為 "About Us"
      And 頁面 "PAGE-001" 的 status 應為 "publish"
      And 以 "REV-002" 查詢修訂版本應存在

  Rule: 後置（狀態）- 回傳被刪除修訂版本的 id 與 parent 資訊

    Example: 刪除後回傳修訂版本摘要
      Given 系統中有頁面 "PAGE-001"，作者 "Alice"，status "publish"
      And 頁面 "PAGE-001" 有修訂版本 "REV-001"
      When 系統永久刪除頁面修訂版本，parentId "PAGE-001"，revisionId "REV-001"
      Then 操作成功
      And 查詢結果應包含 id
      And 查詢結果應包含 parent
