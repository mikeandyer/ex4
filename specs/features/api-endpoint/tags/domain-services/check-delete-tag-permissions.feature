Feature: CheckDeleteTagPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role       |
      | Alice   | AUTHOR     |
      | Bob     | EDITOR     |
      | Charlie | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requester_id 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證刪除標籤權限，tag_id "TAG-001"，requester_id 為匿名，requester_role 為匿名，force true
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requester_role 必須為 Editor 以上

    Example: Author 無法刪除標籤
      When 系統驗證刪除標籤權限，tag_id "TAG-001"，requester_id "Alice"，requester_role "AUTHOR"，force true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- 指定的標籤必須存在

    Example: 標籤不存在時操作失敗
      When 系統驗證刪除標籤權限，tag_id "TAG-NONEXISTENT"，requester_id "Bob"，requester_role "EDITOR"，force true
      Then 操作失敗
      And 錯誤訊息應為 "tag not found"

  Rule: 前置（參數）- tag_id 為必填

    Example: Editor 驗證刪除已存在標籤的權限成功
      Given 系統中有標籤 "TAG-001"，name "Technology"
      When 系統驗證刪除標籤權限，tag_id "TAG-001"，requester_id "Bob"，requester_role "EDITOR"，force true
      Then 操作成功

  Rule: 前置（參數）- force 必須為 true

    Example: force 不為 true 時操作失敗
      Given 系統中有標籤 "TAG-001"，name "Technology"
      When 系統驗證刪除標籤權限，tag_id "TAG-001"，requester_id "Bob"，requester_role "EDITOR"，force false
      Then 操作失敗
      And 錯誤訊息應為 "tags do not support trashing"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Editor 以上對已存在的標籤帶 force=true 具備刪除權限時操作成功

    Example: Editor 驗證成功
      Given 系統中有標籤 "TAG-001"，name "Technology"
      When 系統驗證刪除標籤權限，tag_id "TAG-001"，requester_id "Bob"，requester_role "EDITOR"，force true
      Then 操作成功
