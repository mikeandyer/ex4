Feature: ResolveParentTemplate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 父範本必須存在

    Example: 父範本不存在時操作失敗
      When 系統解析父範本 "mytheme//nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  Rule: 前置（參數）- parent_template_id 為必填且格式為 {theme}//{slug}

    Example: 未提供 parent_template_id 時操作失敗
      When 系統解析父範本 ""
      Then 操作失敗
      And 錯誤訊息應為 "template not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 父範本僅存在於主題檔案時視為無修訂版本

    Example: 父範本僅存在於主題檔案時回傳空結果
      Given 系統中有主題檔案範本 "mytheme//index"，無資料庫記錄
      When 系統解析父範本 "mytheme//index"
      Then 操作成功
      And 查詢結果的資料庫 ID 應為空

  Rule: 後置（狀態）- 父範本有資料庫記錄時回傳其資料庫 ID

    Example: 父範本有資料庫記錄時回傳資料庫 ID
      Given 系統中有範本 "TPL-001"，id "mytheme//index"，wp_id 50
      When 系統解析父範本 "mytheme//index"
      Then 操作成功
      And 查詢結果的資料庫 ID 應為 50
