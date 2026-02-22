Feature: CheckSidebarUpdatePermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證更新側邊欄權限，requester_id 為匿名，requester_role 為匿名，sidebar_id "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Administrator

    Example: Editor 無法更新側邊欄
      When 系統驗證更新側邊欄權限，requester_id "Bob"，requester_role "EDITOR"，sidebar_id "sidebar-1"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 指定的側邊欄必須存在

    Example: 側邊欄不存在時操作失敗
      When 系統驗證更新側邊欄權限，requester_id "Alice"，requester_role "ADMINISTRATOR"，sidebar_id "sidebar-nonexistent"
      Then 操作失敗
      And 錯誤訊息應為 "sidebar not found"

  Rule: 前置（參數）- sidebar_id 為必填

    Example: Administrator 驗證更新已存在的側邊欄權限成功
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"
      When 系統驗證更新側邊欄權限，requester_id "Alice"，requester_role "ADMINISTRATOR"，sidebar_id "sidebar-1"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 對已存在的側邊欄具備更新權限時操作成功

    Example: Administrator 驗證成功
      Given 系統中有側邊欄 "sidebar-1"，name "Primary"
      When 系統驗證更新側邊欄權限，requester_id "Alice"，requester_role "ADMINISTRATOR"，sidebar_id "sidebar-1"
      Then 操作成功
