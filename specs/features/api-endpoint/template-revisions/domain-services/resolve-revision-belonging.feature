Feature: ResolveRevisionBelonging

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父範本必須存在

    Example: 父範本不存在時操作失敗
      When 系統驗證範本修訂版本歸屬，parent_template_id "mytheme//nonexistent"，revision_id "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（狀態）- 修訂版本必須存在

    Example: 修訂版本不存在時操作失敗
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      When 系統驗證範本修訂版本歸屬，parent_template_id "mytheme//index"，revision_id "REV-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（狀態）- 修訂版本的 parent 必須匹配父範本的資料庫 ID

    Example: 修訂版本不屬於指定父範本時操作失敗
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 系統中有範本 "TPL-002"，id "mytheme//single"，wp_id 80
      And 範本 "TPL-002" 有修訂版本 "REV-001"
      When 系統驗證範本修訂版本歸屬，parent_template_id "mytheme//index"，revision_id "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  Rule: 前置（參數）- parent_template_id 為必填

    Example: 未提供 parent_template_id 時操作失敗
      When 系統驗證範本修訂版本歸屬，parent_template_id ""，revision_id "REV-001"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（參數）- revision_id 為必填

    Example: 未提供 revision_id 時操作失敗
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      When 系統驗證範本修訂版本歸屬，parent_template_id "mytheme//index"，revision_id ""
      Then 操作失敗
      And 錯誤訊息應為 "revision not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 修訂版本歸屬驗證成功

    Example: 修訂版本確實屬於指定父範本時操作成功
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      And 範本 "TPL-001" 有修訂版本 "REV-001"
      When 系統驗證範本修訂版本歸屬，parent_template_id "mytheme//index"，revision_id "REV-001"
      Then 操作成功
