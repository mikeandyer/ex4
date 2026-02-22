Feature: ApplyUserUpdate

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統對用戶 "USR-NONEXISTENT" 執行更新，name "New Name"
      Then 操作失敗

  Rule: 前置（參數）- 提供至少一個可更新欄位

    Example: 提供 name 欄位執行更新
      Given 系統中有用戶 "USR-001"，username "target"，name "Old Name"
      When 系統對用戶 "USR-001" 執行更新，name "New Name"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 僅請求中提供的欄位應被更新

    Example: 僅更新 name，其他欄位保持不變
      Given 系統中有用戶 "USR-001"，username "target"，name "Old Name"，description "Old Desc"
      When 系統對用戶 "USR-001" 執行更新，name "New Name"
      Then 操作成功
      And 用戶 "USR-001" 的 name 應為 "New Name"
      And 用戶 "USR-001" 的 description 應為 "Old Desc"

  Rule: 後置（狀態）- password 若提供應經雜湊後儲存

    Example: 更新密碼後以雜湊值儲存
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統對用戶 "USR-001" 執行更新，password "newpassword123"
      Then 操作成功
      And 用戶 "USR-001" 的 password_hash 不為空
      And 用戶 "USR-001" 的 password_hash 不等於 "newpassword123"

  Rule: 後置（狀態）- roles 若提供應完全取代為指定值

    Example: 角色完全取代
      Given 系統中有用戶 "USR-001"，username "target"，roles ["author"]
      When 系統對用戶 "USR-001" 執行更新，roles ["editor"]
      Then 操作成功
      And 用戶 "USR-001" 的 roles 應為 ["editor"]

  Rule: 後置（狀態）- email 若提供應更新為新值

    Example: 更新 email
      Given 系統中有用戶 "USR-001"，username "target"，email "old@example.com"
      When 系統對用戶 "USR-001" 執行更新，email "new@example.com"
      Then 操作成功
      And 用戶 "USR-001" 的 email 應為 "new@example.com"

  Rule: 後置（狀態）- slug 若提供應更新為指定值

    Example: 更新 slug
      Given 系統中有用戶 "USR-001"，username "target"，slug "old-slug"
      When 系統對用戶 "USR-001" 執行更新，slug "new-slug"
      Then 操作成功
      And 用戶 "USR-001" 的 slug 應為 "new-slug"

  Rule: 後置（狀態）- 其他可更新欄位若提供應更新為指定值

    Example: 更新多個個人資料欄位
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統對用戶 "USR-001" 執行更新，first_name "Jane"，last_name "Smith"，nickname "JSmith"，url "https://jane.example.com"，description "Updated bio"，locale "zh_TW"
      Then 操作成功
      And 用戶 "USR-001" 的 first_name 應為 "Jane"
      And 用戶 "USR-001" 的 last_name 應為 "Smith"
      And 用戶 "USR-001" 的 nickname 應為 "JSmith"
      And 用戶 "USR-001" 的 url 應為 "https://jane.example.com"
      And 用戶 "USR-001" 的 description 應為 "Updated bio"
      And 用戶 "USR-001" 的 locale 應為 "zh_TW"

  Rule: 後置（狀態）- meta 若提供應更新為指定值

    Example: 更新 meta
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統對用戶 "USR-001" 執行更新，meta 包含 key "phone" value "0987654321"
      Then 操作成功
      And 用戶 "USR-001" 的 meta "phone" 應為 "0987654321"
