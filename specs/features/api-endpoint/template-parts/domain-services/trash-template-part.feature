Feature: TrashTemplatePart

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 模板組件必須存在

    Example: 模板組件不存在時操作失敗
      When 系統將模板組件 "mytheme//nonexistent" 移至回收桶
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  Rule: 前置（參數）- template_part_id 為必填

    Example: 未提供 template_part_id 時操作失敗
      When 系統將模板組件 "" 移至回收桶
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 模板組件狀態變更為 TRASH

    Example: 模板組件移至回收桶後狀態為 trash
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，status "publish"，area "header"
      When 系統將模板組件 "mytheme//header" 移至回收桶
      Then 操作成功
      And 模板組件 "mytheme//header" 的 status 應為 "trash"

  Rule: 後置（狀態）- 回傳被刪除模板組件的資訊

    Example: 回傳被移至回收桶的模板組件資訊
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，status "publish"，area "header"，title "Header"
      When 系統將模板組件 "mytheme//header" 移至回收桶
      Then 操作成功
      And 查詢結果的 id 應為 "mytheme//header"
      And 查詢結果的 status 應為 "trash"
