Feature: ForceDeleteUser

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 目標用戶必須存在

    Example: 目標用戶不存在時操作失敗
      When 系統永久刪除用戶 "USR-NONEXISTENT"，force true，reassign "USR-ALICE"
      Then 操作失敗
      And 錯誤訊息應為 "user not found"

  Rule: 前置（參數）- force 為必填且必須為 true

    Example: 未提供 force 時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統永久刪除用戶 "USR-001"，force 未提供，reassign "USR-ALICE"
      Then 操作失敗
      And 錯誤訊息應為 "force is required to delete a user"

    Example: force 為 false 時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統永久刪除用戶 "USR-001"，force false，reassign "USR-ALICE"
      Then 操作失敗
      And 錯誤訊息應為 "force is required to delete a user"

  Rule: 前置（參數）- reassign 為必填

    Example: 未提供 reassign 時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統永久刪除用戶 "USR-001"，force true，reassign 未提供
      Then 操作失敗
      And 錯誤訊息應為 "reassign is required"

  Rule: 前置（參數）- reassign 指定的用戶必須存在

    Example: reassign 用戶不存在時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統永久刪除用戶 "USR-001"，force true，reassign "USR-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "reassign user not found"

  Rule: 前置（參數）- reassign 不得指向被刪除用戶自身

    Example: reassign 指向自身時操作失敗
      Given 系統中有用戶 "USR-001"，username "target"
      When 系統永久刪除用戶 "USR-001"，force true，reassign "USR-001"
      Then 操作失敗

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 用戶應從系統中永久移除

    Example: 刪除後以相同 ID 查詢視為不存在
      Given 系統中有用戶 "USR-001"，username "target"
      And 系統中有用戶 "USR-ALICE"，username "alice"
      When 系統永久刪除用戶 "USR-001"，force true，reassign "USR-ALICE"
      Then 操作成功
      And 用戶 "USR-001" 應不存在

  Rule: 後置（狀態）- 被刪除用戶的所有內容應轉移至 reassign 指定的用戶

    Example: 文章 ownership 轉移
      Given 系統中有用戶 "USR-001"，username "target"
      And 系統中有用戶 "USR-ALICE"，username "alice"
      And 用戶 "USR-001" 擁有文章 "POST-001"
      When 系統永久刪除用戶 "USR-001"，force true，reassign "USR-ALICE"
      Then 操作成功
      And 文章 "POST-001" 的作者應為 "USR-ALICE"

  Rule: 後置（狀態）- 用戶相關的中繼資料與 session 應一併清除

    Example: 中繼資料與 session 清除
      Given 系統中有用戶 "USR-001"，username "target"
      And 系統中有用戶 "USR-ALICE"，username "alice"
      When 系統永久刪除用戶 "USR-001"，force true，reassign "USR-ALICE"
      Then 操作成功
      And 用戶 "USR-001" 的 user_meta 應已清除
      And 用戶 "USR-001" 的 session token 應已清除

  Rule: 後置（狀態）- 回傳應包含 deleted: true 與 previous 資料快照

    Example: 回傳刪除確認與快照
      Given 系統中有用戶 "USR-001"，username "target"，name "Target User"
      And 系統中有用戶 "USR-ALICE"，username "alice"
      When 系統永久刪除用戶 "USR-001"，force true，reassign "USR-ALICE"
      Then 操作成功
      And 查詢結果的 deleted 應為 true
      And 查詢結果的 previous.username 應為 "target"
      And 查詢結果的 previous.name 應為 "Target User"
