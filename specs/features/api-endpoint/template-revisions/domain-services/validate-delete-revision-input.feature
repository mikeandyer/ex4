Feature: ValidateDeleteRevisionInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父範本必須存在

    Example: 父範本不存在時操作失敗
      When 系統驗證刪除範本修訂版本輸入，parent_template_id "mytheme//nonexistent"，revision_id "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      When 系統驗證刪除範本修訂版本輸入，parent_template_id "mytheme//index"，revision_id "REV-NONEXISTENT"，force true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- 修訂版本的 parent 必須匹配父範本的資料庫 ID

    Example: 修訂版本不屬於指定父範本時操作失敗
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 系統中有範本 "TPL-002"，id "mytheme//single"，wp_id 80
      And 範本 "TPL-002" 有修訂版本 "REV-001"
      When 系統驗證刪除範本修訂版本輸入，parent_template_id "mytheme//index"，revision_id "REV-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- force 必須為 true

    Example: force 為 false 時操作失敗
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 範本 "TPL-001" 有修訂版本 "REV-001"
      When 系統驗證刪除範本修訂版本輸入，parent_template_id "mytheme//index"，revision_id "REV-001"，force false
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

    Example: 未提供 force 時操作失敗
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 範本 "TPL-001" 有修訂版本 "REV-001"
      When 系統驗證刪除範本修訂版本輸入，parent_template_id "mytheme//index"，revision_id "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revisions do not support trashing"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有前置條件滿足時驗證成功

    Example: 所有條件合法時驗證通過
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 範本 "TPL-001" 有修訂版本 "REV-001"
      When 系統驗證刪除範本修訂版本輸入，parent_template_id "mytheme//index"，revision_id "REV-001"，force true
      Then 操作成功
