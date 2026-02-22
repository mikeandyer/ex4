Feature: InsertUserRecord

  Background:
    Given 系統中有以下用戶：
      | name  | role          |
      | Alice | ADMINISTRATOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- username 與 email 為必要寫入欄位

    Example: 提供基本必填欄位建立用戶成功
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"
      Then 操作成功

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- id 應由系統自動產生

    Example: 建立用戶後 id 由系統自動產生
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"
      Then 操作成功
      And 用戶 "john" 的 id 不為空

  Rule: 後置（狀態）- password 應經雜湊後儲存

    Example: 建立用戶後密碼以雜湊值儲存
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"
      Then 操作成功
      And 用戶 "john" 的 password_hash 不為空
      And 用戶 "john" 的 password_hash 不等於 "secret123"

  Rule: 後置（狀態）- roles 未指定時應預設為 subscriber

    Example: 未指定角色時預設為 subscriber
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"
      Then 操作成功
      And 用戶 "john" 的 roles 應為 ["subscriber"]

  Rule: 後置（狀態）- roles 指定時應為指定值

    Example: 指定角色為 editor
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"，roles ["editor"]
      Then 操作成功
      And 用戶 "john" 的 roles 應為 ["editor"]

  Rule: 後置（狀態）- slug 未提供時應自動從 username 產生

    Example: 自動從 username 產生 slug
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"
      Then 操作成功
      And 用戶 "john" 的 slug 應為 "john"

  Rule: 後置（狀態）- slug 碰撞時應自動加數字後綴

    Example: slug 碰撞時自動加 -2 後綴
      Given 系統中有用戶 "USR-EXISTING"，slug "john"
      When 系統對用戶執行建立，username "john2"，email "john2@example.com"，password "secret123"，slug "john"
      Then 操作成功
      And 用戶 "john2" 的 slug 應為 "john-2"

  Rule: 後置（狀態）- 提供自訂 slug 時應使用指定值

    Example: 自訂 slug 應正確寫入
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"，slug "custom-john"
      Then 操作成功
      And 用戶 "john" 的 slug 應為 "custom-john"

  Rule: 後置（狀態）- registered_date 應由系統自動設為當前時間

    Example: 建立用戶後 registered_date 自動設定
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"
      Then 操作成功
      And 用戶 "john" 的 registered_date 不為空

  Rule: 後置（狀態）- 可選欄位若提供應設定為指定值

    Example: 提供個人資料欄位時正確寫入
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"，name "John Doe"，first_name "John"，last_name "Doe"，nickname "Johnny"，url "https://john.example.com"，description "A developer"，locale "en_US"
      Then 操作成功
      And 用戶 "john" 的 name 應為 "John Doe"
      And 用戶 "john" 的 first_name 應為 "John"
      And 用戶 "john" 的 last_name 應為 "Doe"
      And 用戶 "john" 的 nickname 應為 "Johnny"
      And 用戶 "john" 的 url 應為 "https://john.example.com"
      And 用戶 "john" 的 description 應為 "A developer"
      And 用戶 "john" 的 locale 應為 "en_US"

  Rule: 後置（狀態）- meta 若提供應設定對應的自訂中繼資料

    Example: 提供 meta 時正確寫入
      When 系統對用戶執行建立，username "john"，email "john@example.com"，password "secret123"，meta 包含 key "phone" value "0912345678"
      Then 操作成功
      And 用戶 "john" 的 meta "phone" 應為 "0912345678"
