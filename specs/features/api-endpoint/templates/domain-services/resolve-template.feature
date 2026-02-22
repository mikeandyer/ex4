Feature: ResolveTemplate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 範本必須存在

    Example: 範本不存在時操作失敗
      When 系統解析範本 "mytheme//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（參數）- template_id 為必填且格式為 {theme}//{slug}

    Example: 未提供 template_id 時操作失敗
      When 系統解析範本 ""
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 回傳範本的完整資料

    Example: 資料庫自訂範本回傳完整資料
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，source "custom"，status "publish"，作者 "Alice"
      When 系統解析範本 "mytheme//index"
      Then 操作成功
      And 查詢結果的 id 應為 "mytheme//index"
      And 查詢結果的 slug 應為 "index"
      And 查詢結果的 theme 應為 "mytheme"
      And 查詢結果的 type 應為 "wp_template"
      And 查詢結果的 source 應為 "custom"
      And 查詢結果的 status 應為 "publish"

    Example: 主題檔案範本回傳完整資料
      Given 系統中有主題檔案範本 "mytheme//single"
      When 系統解析範本 "mytheme//single"
      Then 操作成功
      And 查詢結果的 id 應為 "mytheme//single"
      And 查詢結果的 source 應為 "theme"
      And 查詢結果的 has_theme_file 應為 true
