Feature: ResolveListVisibility

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Eve     | SUBSCRIBER    |
    And 系統中有以下佈景主題：
      | stylesheet    | status   |
      | mytheme       | active   |
      | twentytwenty  | inactive |
      | flavor        | inactive |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- requested_status 為可選且接受 active 或 inactive

    Example: 指定 requested_status 為 active 時僅回傳 active 佈景主題
      When 系統解析佈景主題列表可見範圍，requester_role "ADMINISTRATOR"，requested_status "active"
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 stylesheet 應為 "mytheme"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 非 Administrator 用戶僅回傳 active 佈景主題

    Example: Editor 僅可見 active 佈景主題
      When 系統解析佈景主題列表可見範圍，requester_role "EDITOR"
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 stylesheet 應為 "mytheme"

    Example: Subscriber 僅可見 active 佈景主題
      When 系統解析佈景主題列表可見範圍，requester_role "SUBSCRIBER"
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 stylesheet 應為 "mytheme"

  Rule: 後置（狀態）- Administrator 不帶 requested_status 時回傳所有佈景主題

    Example: Administrator 不帶 status 時回傳全部
      When 系統解析佈景主題列表可見範圍，requester_role "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的筆數應為 3

  Rule: 後置（狀態）- Administrator 帶 requested_status=active 時僅回傳 active 佈景主題

    Example: Administrator 篩選 active 佈景主題
      When 系統解析佈景主題列表可見範圍，requester_role "ADMINISTRATOR"，requested_status "active"
      Then 操作成功
      And 查詢結果的筆數應為 1
      And 查詢結果的第 1 筆 status 應為 "active"

  Rule: 後置（狀態）- Administrator 帶 requested_status=inactive 時僅回傳 inactive 佈景主題

    Example: Administrator 篩選 inactive 佈景主題
      When 系統解析佈景主題列表可見範圍，requester_role "ADMINISTRATOR"，requested_status "inactive"
      Then 操作成功
      And 查詢結果的筆數應為 2
      And 查詢結果的第 1 筆 status 應為 "inactive"
      And 查詢結果的第 2 筆 status 應為 "inactive"

  Rule: 後置（狀態）- 不支援分頁一律回傳完整列表

    Example: 回傳完整列表無分頁
      When 系統解析佈景主題列表可見範圍，requester_role "ADMINISTRATOR"
      Then 操作成功
      And 查詢結果的筆數應為 3
