Feature: ValidateUpdateExistence

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 模板組件必須存在

    Example: 模板組件不存在時操作失敗
      When 系統驗證更新模板組件存在性，template_part_id "mytheme//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  Rule: 前置（參數）- template_part_id 為必填且格式為 {theme}//{slug}

    Example: 未提供 template_part_id 時操作失敗
      When 系統驗證更新模板組件存在性，template_part_id ""
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 模板組件存在時驗證成功

    Example: 資料庫模板組件存在時驗證通過
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"
      When 系統驗證更新模板組件存在性，template_part_id "mytheme//header"
      Then 操作成功

    Example: 主題檔案模板組件存在時驗證通過
      Given 系統中有主題檔案模板組件 "mytheme//footer"，area "footer"
      When 系統驗證更新模板組件存在性，template_part_id "mytheme//footer"
      Then 操作成功
