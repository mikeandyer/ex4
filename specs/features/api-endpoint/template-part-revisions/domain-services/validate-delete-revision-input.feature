Feature: ValidateDeleteRevisionInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父模板組件必須存在

    Example: 父模板組件不存在時操作失敗
      When 系統驗證刪除修訂版本輸入，parent_template_part_id "mytheme//nonexistent"，revision_id "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      When 系統驗證刪除修訂版本輸入，parent_template_part_id "mytheme//header"，revision_id "REV-NONEXISTENT"，force true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- 修訂版本的 parent 必須匹配父模板組件的資料庫 ID

    Example: 修訂版本不屬於指定父模板組件時操作失敗
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 系統中有模板組件 "TPR-PARENT-002"，id "mytheme//footer"，wp_id 99
      And 模板組件 "TPR-PARENT-002" 有修訂版本 "REV-001"
      When 系統驗證刪除修訂版本輸入，parent_template_part_id "mytheme//header"，revision_id "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- force 必須為 true

    Example: force 為 false 時操作失敗
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有修訂版本 "REV-001"
      When 系統驗證刪除修訂版本輸入，parent_template_part_id "mytheme//header"，revision_id "REV-001"，force false
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

    Example: 未提供 force 時操作失敗
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有修訂版本 "REV-001"
      When 系統驗證刪除修訂版本輸入，parent_template_part_id "mytheme//header"，revision_id "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有前置條件滿足時驗證成功

    Example: 所有條件合法時驗證通過
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      And 模板組件 "TPR-PARENT-001" 有修訂版本 "REV-001"
      When 系統驗證刪除修訂版本輸入，parent_template_part_id "mytheme//header"，revision_id "REV-001"，force true
      Then 操作成功
