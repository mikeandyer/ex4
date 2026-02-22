Feature: ForceDeleteRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      When 系統永久刪除範本修訂版本 "REV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- revision_id 為必填

    Example: 未提供 revision_id 時操作失敗
      When 系統永久刪除範本修訂版本 ""
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 修訂版本從資料庫中永久移除

    Example: 刪除後以相同 revision_id 查詢視為不存在
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 範本 "TPL-001" 有修訂版本 "REV-001"
      When 系統永久刪除範本修訂版本 "REV-001"
      Then 操作成功
      And 以 revision_id "REV-001" 查詢應視為不存在

  Rule: 後置（狀態）- 刪除修訂版本不影響父範本的狀態與內容

    Example: 父範本不受影響
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50，status "publish"
      And 範本 "TPL-001" 有修訂版本 "REV-001"
      When 系統永久刪除範本修訂版本 "REV-001"
      Then 操作成功
      And 範本 "TPL-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- 父範本的修訂版本數量減少 1

    Example: 刪除後修訂版本數量減少
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 範本 "TPL-001" 有 3 筆修訂版本
      And 範本 "TPL-001" 有修訂版本 "REV-001"
      When 系統永久刪除範本修訂版本 "REV-001"
      Then 操作成功
      And 範本 "TPL-001" 的修訂版本數量應為 2

  Rule: 後置（狀態）- 回傳被刪除修訂版本的完整資訊

    Example: 回傳被刪除修訂版本的 id 與 parent
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 範本 "TPL-001" 有修訂版本 "REV-001"
      When 系統永久刪除範本修訂版本 "REV-001"
      Then 操作成功
      And 查詢結果的 id 應為 "REV-001"
      And 查詢結果的 parent 應為 50
