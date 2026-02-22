Feature: FilterUserResponseByContext

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |
    And 系統中有用戶 "USR-001"，完整資料如下：
      | field               | value                       |
      | id                  | USR-001                     |
      | username            | johndoe                     |
      | name                | John Doe                    |
      | first_name          | John                        |
      | last_name           | Doe                         |
      | email               | john@example.com            |
      | url                 | https://john.example.com    |
      | description         | A developer                 |
      | link                | https://site.com/author/john|
      | locale              | en_US                       |
      | nickname            | Johnny                      |
      | slug                | johndoe                     |
      | registered_date     | 2025-01-15T10:00:00         |
      | roles               | author                      |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- context 決定欄位過濾邏輯

    Example: 以不同 context 取得不同欄位集合
      When 系統依 context "view" 過濾用戶 "USR-001" 的回應欄位
      Then 操作成功

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- view context 應回傳公開欄位

    Example: view context 回傳公開欄位
      When 系統依 context "view" 過濾用戶 "USR-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "avatar_urls"
      And 查詢結果應包含欄位 "meta"
      And 查詢結果不應包含欄位 "username"
      And 查詢結果不應包含欄位 "email"
      And 查詢結果不應包含欄位 "roles"
      And 查詢結果不應包含欄位 "password"

  Rule: 後置（狀態）- edit context 應回傳所有欄位（不含 password）

    Example: edit context 回傳完整欄位
      When 系統依 context "edit" 過濾用戶 "USR-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "username"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "first_name"
      And 查詢結果應包含欄位 "last_name"
      And 查詢結果應包含欄位 "email"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "description"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "locale"
      And 查詢結果應包含欄位 "nickname"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "registered_date"
      And 查詢結果應包含欄位 "roles"
      And 查詢結果應包含欄位 "capabilities"
      And 查詢結果應包含欄位 "extra_capabilities"
      And 查詢結果應包含欄位 "avatar_urls"
      And 查詢結果應包含欄位 "meta"
      And 查詢結果不應包含欄位 "password"

  Rule: 後置（狀態）- embed context 應回傳精簡欄位

    Example: embed context 回傳精簡欄位
      When 系統依 context "embed" 過濾用戶 "USR-001" 的回應欄位
      Then 操作成功
      And 查詢結果應包含欄位 "id"
      And 查詢結果應包含欄位 "name"
      And 查詢結果應包含欄位 "url"
      And 查詢結果應包含欄位 "link"
      And 查詢結果應包含欄位 "slug"
      And 查詢結果應包含欄位 "avatar_urls"
      And 查詢結果不應包含欄位 "description"
      And 查詢結果不應包含欄位 "email"
      And 查詢結果不應包含欄位 "roles"
      And 查詢結果不應包含欄位 "meta"
      And 查詢結果不應包含欄位 "password"

  Rule: 後置（狀態）- password 欄位永遠不出現在任何回應中

    Example: 任何 context 下 password 都不出現
      When 系統依 context "edit" 過濾用戶 "USR-001" 的回應欄位
      Then 操作成功
      And 查詢結果不應包含欄位 "password"
