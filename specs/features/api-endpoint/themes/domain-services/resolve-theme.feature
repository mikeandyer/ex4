Feature: ResolveTheme

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 佈景主題必須存在

    Example: 佈景主題不存在時操作失敗
      When 系統解析佈景主題 "nonexistent-theme"
      Then 操作失敗
      And 錯誤訊息應為 "theme not found"

  Rule: 前置（參數）- stylesheet 為必填且不可為空字串

    Example: stylesheet 為空字串時操作失敗
      When 系統解析佈景主題 ""
      Then 操作失敗
      And 錯誤訊息應為 "theme not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 回傳佈景主題的完整資料

    Example: active 佈景主題回傳完整資料
      Given 系統中有佈景主題 "mytheme"，status "active"，name "My Theme"，version "1.0.0"
      When 系統解析佈景主題 "mytheme"
      Then 操作成功
      And 查詢結果的 stylesheet 應為 "mytheme"
      And 查詢結果的 status 應為 "active"
      And 查詢結果的 name 應為 "My Theme"

  Rule: 後置（狀態）- 判定佈景主題的 status

    Example: inactive 佈景主題 status 為 inactive
      Given 系統中有佈景主題 "twentytwenty"，status "inactive"，name "Twenty Twenty"
      When 系統解析佈景主題 "twentytwenty"
      Then 操作成功
      And 查詢結果的 status 應為 "inactive"

  Rule: 後置（狀態）- 判定是否為子佈景主題

    Example: 子佈景主題的 template 指向父佈景主題
      Given 系統中有佈景主題 "mytheme-child"，status "active"，stylesheet "mytheme-child"，template "mytheme"
      When 系統解析佈景主題 "mytheme-child"
      Then 操作成功
      And 查詢結果的 stylesheet 應為 "mytheme-child"
      And 查詢結果的 template 應為 "mytheme"

    Example: 非子佈景主題的 template 等於自身的 stylesheet
      Given 系統中有佈景主題 "mytheme"，status "active"，stylesheet "mytheme"，template "mytheme"
      When 系統解析佈景主題 "mytheme"
      Then 操作成功
      And 查詢結果的 stylesheet 應為 "mytheme"
      And 查詢結果的 template 應為 "mytheme"
