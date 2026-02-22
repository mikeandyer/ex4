Feature: ValidateInstallInput

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 系統中不得已存在相同 slug 的外掛

    Example: 外掛已安裝時操作失敗
      Given 系統中有外掛 "PLG-001"，slug "akismet"，status "active"
      When 系統驗證安裝外掛輸入，slug "akismet"
      Then 操作失敗
      And 錯誤訊息應為 "plugin already installed"

  Rule: 前置（參數）- slug 為必填

    Example: 未提供 slug 時操作失敗
      When 系統驗證安裝外掛輸入，slug 為空
      Then 操作失敗
      And 錯誤訊息應為 "slug is required"

  Rule: 前置（參數）- slug 必須在外部套件庫中存在

    Example: slug 在套件庫中不存在時操作失敗
      When 系統驗證安裝外掛輸入，slug "nonexistent-plugin-xyz"
      Then 操作失敗
      And 錯誤訊息應為 "plugin not found on wordpress.org"

  Rule: 前置（參數）- status 若提供必須為 active 或 inactive

    Example: 無效的 status 值操作失敗
      When 系統驗證安裝外掛輸入，slug "akismet"，status "unknown"
      Then 操作失敗
      And 錯誤訊息應為 "invalid plugin status"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法輸入驗證通過

    Example: 有效 slug 且無 status 時驗證成功
      When 系統驗證安裝外掛輸入，slug "akismet"
      Then 操作成功

    Example: 有效 slug 且 status 為 active 時驗證成功
      When 系統驗證安裝外掛輸入，slug "akismet"，status "active"
      Then 操作成功
