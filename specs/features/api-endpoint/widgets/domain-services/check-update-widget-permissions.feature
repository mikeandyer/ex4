Feature: CheckUpdateWidgetPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證更新小工具權限，widgetId "text-2"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法更新小工具
      When 系統驗證更新小工具權限，widgetId "text-2"，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 指定的小工具必須存在

    Example: 小工具不存在時操作失敗
      When 系統驗證更新小工具權限，widgetId "text-999"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "widget not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 驗證更新小工具權限成功

    Example: Administrator 驗證更新小工具權限成功
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統驗證更新小工具權限，widgetId "text-2"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
