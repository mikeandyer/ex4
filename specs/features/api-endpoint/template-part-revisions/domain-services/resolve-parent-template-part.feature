Feature: ResolveParentTemplatePart

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父模板組件必須存在

    Example: 父模板組件不存在時操作失敗
      When 系統解析父模板組件 "mytheme//nonexistent-part"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  Rule: 前置（參數）- parent_template_part_id 為必填且格式為 {theme}//{slug}

    Example: 未提供 parent_template_part_id 時操作失敗
      When 系統解析父模板組件 ""
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 父模板組件僅存在於主題檔案時視為無修訂版本

    Example: 父模板組件僅存在於主題檔案時回傳空結果
      Given 系統中有主題檔案模板組件 "mytheme//header"，無資料庫記錄
      When 系統解析父模板組件 "mytheme//header"
      Then 操作成功
      And 查詢結果的資料庫 ID 應為空

  Rule: 後置（狀態）- 父模板組件有資料庫記錄時回傳其資料庫 ID

    Example: 父模板組件有資料庫記錄時回傳資料庫 ID
      Given 系統中有模板組件 "TPR-PARENT-001"，id "mytheme//header"，wp_id 42
      When 系統解析父模板組件 "mytheme//header"
      Then 操作成功
      And 查詢結果的資料庫 ID 應為 42
