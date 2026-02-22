Feature: ValidateUpdateExistence

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 範本必須存在

    Example: 範本不存在時操作失敗
      When 系統驗證更新範本存在性，template_id "mytheme//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（參數）- template_id 為必填且格式為 {theme}//{slug}

    Example: 未提供 template_id 時操作失敗
      When 系統驗證更新範本存在性，template_id ""
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 範本存在時驗證成功

    Example: 資料庫範本存在時驗證通過
      Given 系統中有範本 "TPL-001"，id "mytheme//index"
      When 系統驗證更新範本存在性，template_id "mytheme//index"
      Then 操作成功

    Example: 主題檔案範本存在時驗證通過
      Given 系統中有主題檔案範本 "mytheme//single"
      When 系統驗證更新範本存在性，template_id "mytheme//single"
      Then 操作成功
