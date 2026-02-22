Feature: ForceDeleteRevision

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      When 系統永久刪除模板組件修訂版本 "REV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- revision_id 為必填

    Example: 未提供 revision_id 時操作失敗
      When 系統永久刪除模板組件修訂版本 ""
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 修訂版本從資料庫中永久移除

    Example: 刪除後以相同 revision_id 查詢視為不存在
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有修訂版本 "REV-001"
      When 系統永久刪除模板組件修訂版本 "REV-001"
      Then 操作成功
      And 以 revision_id "REV-001" 查詢應視為不存在

  Rule: 後置（狀態）- 刪除修訂版本不影響父模板組件的狀態與內容

    Example: 父模板組件不受影響
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42，status "publish"
      And 模板組件 "TPR-PARENT-001" 有修訂版本 "REV-001"
      When 系統永久刪除模板組件修訂版本 "REV-001"
      Then 操作成功
      And 模板組件 "TPR-PARENT-001" 的 status 應為 "publish"

  Rule: 後置（狀態）- 父模板組件的修訂版本數量減少 1

    Example: 刪除後修訂版本數量減少
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有 3 筆修訂版本
      And 模板組件 "TPR-PARENT-001" 有修訂版本 "REV-001"
      When 系統永久刪除模板組件修訂版本 "REV-001"
      Then 操作成功
      And 模板組件 "TPR-PARENT-001" 的修訂版本數量應為 2
