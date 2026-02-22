Feature: ForceDeleteWidget

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統永久刪除小工具 "text-2"，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法永久刪除小工具
      When 系統永久刪除小工具 "text-2"，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 指定的小工具必須存在

    Example: 小工具不存在時操作失敗
      When 系統永久刪除小工具 "text-999"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作失敗
      And 錯誤訊息應為 "widget not found"

  Rule: 前置（參數）- force 為 true 時執行永久刪除

    Example: force=true 執行永久刪除
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統永久刪除小工具 "text-2"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 小工具應從所有側邊欄中永久移除

    Example: 刪除後以相同 ID 查詢視為不存在
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統永久刪除小工具 "text-2"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 小工具 "text-2" 應不存在

  Rule: 後置（狀態）- 小工具的 instance 資料應一併刪除

    Example: 刪除後 instance 資料清除
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"，instance title "My Widget"
      When 系統永久刪除小工具 "text-2"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 小工具 "text-2" 的 instance 應不存在

  Rule: 後置（狀態）- 回傳應包含 deleted: true 與被刪除小工具的資料快照

    Example: 回傳刪除確認與快照
      Given 系統中有小工具 "text-2"，id_base "text"，sidebar "sidebar-1"
      When 系統永久刪除小工具 "text-2"，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的 deleted 應為 true
      And 查詢結果的 previous.id 應為 "text-2"
      And 查詢結果的 previous.id_base 應為 "text"
      And 查詢結果的 previous.sidebar 應為 "sidebar-1"
