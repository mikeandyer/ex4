Feature: ValidateCreateWidgetInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- id_base 為必填

    Example: 未提供 id_base 時操作失敗
      When 系統驗證建立小工具輸入，id_base 未提供，sidebar "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "id_base is required"

  Rule: 前置（參數）- sidebar 為必填

    Example: 未提供 sidebar 時操作失敗
      When 系統驗證建立小工具輸入，id_base "text"，sidebar 未提供
      Then 操作失敗
      And 錯誤訊息應為 "sidebar is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法輸入驗證成功

    Example: 提供 id_base 與 sidebar 驗證成功
      When 系統驗證建立小工具輸入，id_base "text"，sidebar "sidebar-1"
      Then 操作成功
