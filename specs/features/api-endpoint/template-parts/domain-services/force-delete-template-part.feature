Feature: ForceDeleteTemplatePart

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 模板組件必須存在

    Example: 模板組件不存在時操作失敗
      When 系統永久刪除模板組件 "mytheme//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  Rule: 前置（參數）- template_part_id 為必填

    Example: 未提供 template_part_id 時操作失敗
      When 系統永久刪除模板組件 ""
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 自訂模板組件從資料庫永久移除

    Example: 自訂模板組件刪除後查詢視為不存在
      Given 系統中有模板組件 "TP-001"，id "mytheme//custom-header"，source "custom"，has_theme_file false，area "header"
      When 系統永久刪除模板組件 "mytheme//custom-header"
      Then 操作成功
      And 以 template_part_id "mytheme//custom-header" 查詢應視為不存在

  Rule: 後置（狀態）- 主題覆蓋模板組件刪除後恢復主題原始版本

    Example: 主題覆蓋模板組件刪除後恢復主題原始版本
      Given 系統中有主題檔案模板組件 "mytheme//header"，area "header"
      And 系統中有模板組件 "TP-001"，id "mytheme//header"，source "custom"，has_theme_file true，area "header"，title "Custom Header"
      When 系統永久刪除模板組件 "mytheme//header"
      Then 操作成功
      And 以 template_part_id "mytheme//header" 查詢時 source 應為 "theme"

  Rule: 後置（狀態）- 刪除後回傳被刪除模板組件的完整資訊

    Example: 回傳被永久刪除的模板組件資訊
      Given 系統中有模板組件 "TP-001"，id "mytheme//custom-header"，source "custom"，has_theme_file false，area "header"，title "Custom Header"
      When 系統永久刪除模板組件 "mytheme//custom-header"
      Then 操作成功
      And 查詢結果的 id 應為 "mytheme//custom-header"
      And 查詢結果的 title 應為 "Custom Header"
