Feature: TrashTemplate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 範本必須存在

    Example: 範本不存在時操作失敗
      When 系統將範本 "mytheme//nonexistent" 移至回收桶
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（參數）- template_id 為必填

    Example: 未提供 template_id 時操作失敗
      When 系統將範本 "" 移至回收桶
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 範本狀態變更為 TRASH

    Example: 範本移至回收桶後狀態為 trash
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，status "publish"
      When 系統將範本 "mytheme//index" 移至回收桶
      Then 操作成功
      And 範本 "mytheme//index" 的 status 應為 "trash"

  Rule: 後置（狀態）- 回傳被刪除範本的資訊

    Example: 回傳被移至回收桶的範本資訊
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，status "publish"，title "Index"
      When 系統將範本 "mytheme//index" 移至回收桶
      Then 操作成功
      And 查詢結果的 id 應為 "mytheme//index"
      And 查詢結果的 slug 應為 "index"
      And 查詢結果的 status 應為 "trash"
