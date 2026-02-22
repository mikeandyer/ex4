Feature: DeactivateWidget

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統停用小工具 "text-2"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法停用小工具
      When 系統停用小工具 "text-2"，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 指定的小工具必須存在

    Example: 小工具不存在時操作失敗
      When 系統停用小工具 "text-999"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "widget not found"

  Rule: 前置（參數）- 停用為預設刪除行為

    Example: 不指定 force 時執行停用
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統停用小工具 "text-2"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 小工具的 sidebar 應變更為 wp_inactive_widgets

    Example: 停用後 sidebar 變為停用區
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統停用小工具 "text-2"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 小工具 "text-2" 的 sidebar 應為 "wp_inactive_widgets"

  Rule: 後置（狀態）- 小工具的 instance 設定應保留不刪除

    Example: 停用後 instance 設定保留
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"，instance title "My Widget"
      When 系統停用小工具 "text-2"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 小工具 "text-2" 的 instance title 應為 "My Widget"
