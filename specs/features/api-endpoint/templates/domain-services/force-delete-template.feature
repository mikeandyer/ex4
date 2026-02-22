Feature: ForceDeleteTemplate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 範本必須存在

    Example: 範本不存在時操作失敗
      When 系統永久刪除範本 "mytheme//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（參數）- template_id 為必填

    Example: 未提供 template_id 時操作失敗
      When 系統永久刪除範本 ""
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 自訂範本從資料庫永久移除

    Example: 自訂範本刪除後查詢視為不存在
      Given 系統中有範本 "TPL-001"，id "mytheme//custom-page"，source "custom"，has_theme_file false
      When 系統永久刪除範本 "mytheme//custom-page"
      Then 操作成功
      And 以 template_id "mytheme//custom-page" 查詢應視為不存在

  Rule: 後置（狀態）- 主題覆蓋範本刪除後恢復主題原始版本

    Example: 主題覆蓋範本刪除後恢復主題原始版本
      Given 系統中有主題檔案範本 "mytheme//index"
      And 系統中有範本 "TPL-001"，id "mytheme//index"，source "custom"，has_theme_file true，title "Custom Index"
      When 系統永久刪除範本 "mytheme//index"
      Then 操作成功
      And 以 template_id "mytheme//index" 查詢時 source 應為 "theme"

  Rule: 後置（狀態）- 回傳被刪除範本的完整資訊且 deleted 欄位為 true

    Example: 回傳被永久刪除的範本資訊
      Given 系統中有範本 "TPL-001"，id "mytheme//custom-page"，source "custom"，has_theme_file false，title "Custom Page"
      When 系統永久刪除範本 "mytheme//custom-page"
      Then 操作成功
      And 查詢結果的 id 應為 "mytheme//custom-page"
      And 查詢結果的 deleted 應為 true

  Rule: 後置（狀態）- 刪除不影響其他範本

    Example: 刪除範本不影響其他範本
      Given 系統中有範本 "TPL-001"，id "mytheme//custom-page"，source "custom"，has_theme_file false
      And 系統中有範本 "TPL-002"，id "mytheme//index"，source "custom"
      When 系統永久刪除範本 "mytheme//custom-page"
      Then 操作成功
      And 範本 "mytheme//index" 仍然存在
