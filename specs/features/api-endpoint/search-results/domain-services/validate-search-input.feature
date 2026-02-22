Feature: ValidateSearchInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- search 必須為非空字串

    Example: search 為空字串時操作失敗
      When 系統驗證搜尋輸入，search ""，type "post"，per_page 10，page 1，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "search parameter is required"

    Example: 未提供 search 時操作失敗
      When 系統驗證搜尋輸入，type "post"，per_page 10，page 1，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "search parameter is required"

  Rule: 前置（參數）- type 若提供必須為有效值

    Example: type 為無效值時操作失敗
      When 系統驗證搜尋輸入，search "hello"，type "invalid"，per_page 10，page 1，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "invalid type"

  Rule: 前置（參數）- subtype 若提供必須為有效值

    Example: subtype 為無效值時操作失敗
      When 系統驗證搜尋輸入，search "hello"，type "post"，subtype "invalid"，per_page 10，page 1，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "invalid subtype"

  Rule: 前置（參數）- per_page 不得超過 100

    Example: per_page 超過 100 時操作失敗
      When 系統驗證搜尋輸入，search "hello"，type "post"，per_page 101，page 1，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "per_page must not exceed 100"

  Rule: 前置（參數）- page 必須為正整數

    Example: page 為 0 時操作失敗
      When 系統驗證搜尋輸入，search "hello"，type "post"，per_page 10，page 0，context "view"
      Then 操作失敗
      And 錯誤訊息應為 "invalid page"

  Rule: 前置（參數）- context 若提供必須為 view 或 embed

    Example: context 為無效值時操作失敗
      When 系統驗證搜尋輸入，search "hello"，type "post"，per_page 10，page 1，context "edit"
      Then 操作失敗
      And 錯誤訊息應為 "invalid context"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有參數合法時驗證通過

    Example: 合法參數驗證成功
      When 系統驗證搜尋輸入，search "hello"，type "post"，per_page 10，page 1，context "view"
      Then 操作成功

    Example: 僅提供必填參數時使用預設值驗證成功
      When 系統驗證搜尋輸入，search "hello"
      Then 操作成功
