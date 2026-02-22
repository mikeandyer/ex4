Feature: CheckGetPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證取得佈景主題權限，requester_id 為匿名，requester_role 為匿名，theme_status "active"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- 若 theme_status 為 inactive 則 requester_role 必須為 Administrator

    Example: Editor 無法取得 inactive 佈景主題
      When 系統驗證取得佈景主題權限，requester_id "Bob"，requester_role "EDITOR"，theme_status "inactive"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法取得 inactive 佈景主題
      When 系統驗證取得佈景主題權限，requester_id "Eve"，requester_role "SUBSCRIBER"，theme_status "inactive"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- 若 theme_status 為 active 則任何已認證用戶皆可存取

    Example: Subscriber 可取得 active 佈景主題
      When 系統驗證取得佈景主題權限，requester_id "Eve"，requester_role "SUBSCRIBER"，theme_status "active"
      Then 操作成功

    Example: Editor 可取得 active 佈景主題
      When 系統驗證取得佈景主題權限，requester_id "Bob"，requester_role "EDITOR"，theme_status "active"
      Then 操作成功

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 可取得任何狀態的佈景主題

    Example: Administrator 取得 inactive 佈景主題權限成功
      When 系統驗證取得佈景主題權限，requester_id "Alice"，requester_role "ADMINISTRATOR"，theme_status "inactive"
      Then 操作成功

    Example: Administrator 取得 active 佈景主題權限成功
      When 系統驗證取得佈景主題權限，requester_id "Alice"，requester_role "ADMINISTRATOR"，theme_status "active"
      Then 操作成功
