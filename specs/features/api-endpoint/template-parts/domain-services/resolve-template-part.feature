Feature: ResolveTemplatePart

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 模板組件必須存在

    Example: 模板組件不存在時操作失敗
      When 系統解析模板組件 "mytheme//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  Rule: 前置（參數）- template_part_id 為必填且格式為 {theme}//{slug}

    Example: 未提供 template_part_id 時操作失敗
      When 系統解析模板組件 ""
      Then 操作失敗
      And 錯誤訊息應為 "template part not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 回傳模板組件的完整資料

    Example: 資料庫自訂模板組件回傳完整資料
      Given 系統中有模板組件 "TP-001"，id "mytheme//header"，source "custom"，area "header"，status "publish"，作者 "Alice"
      When 系統解析模板組件 "mytheme//header"
      Then 操作成功
      And 查詢結果的 id 應為 "mytheme//header"
      And 查詢結果的 slug 應為 "header"
      And 查詢結果的 theme 應為 "mytheme"
      And 查詢結果的 type 應為 "wp_template_part"
      And 查詢結果的 source 應為 "custom"
      And 查詢結果的 area 應為 "header"
      And 查詢結果的 status 應為 "publish"

    Example: 主題檔案模板組件回傳完整資料
      Given 系統中有主題檔案模板組件 "mytheme//footer"，area "footer"
      When 系統解析模板組件 "mytheme//footer"
      Then 操作成功
      And 查詢結果的 id 應為 "mytheme//footer"
      And 查詢結果的 source 應為 "theme"
      And 查詢結果的 has_theme_file 應為 true
