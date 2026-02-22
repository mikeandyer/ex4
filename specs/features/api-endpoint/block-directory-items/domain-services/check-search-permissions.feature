Feature: CheckSearchPermissions

  Background:
    Given 系統中有以下用戶：
      | name    | role          |
      | Alice   | ADMINISTRATOR |
      | Bob     | EDITOR        |
      | Charlie | AUTHOR        |
      | Eve     | SUBSCRIBER    |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證搜尋區塊目錄權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法搜尋區塊目錄
      When 系統驗證搜尋區塊目錄權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Author 無法搜尋區塊目錄
      When 系統驗證搜尋區塊目錄權限，requesterId "Charlie"，requesterRole "AUTHOR"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

    Example: Subscriber 無法搜尋區塊目錄
      When 系統驗證搜尋區塊目錄權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統驗證搜尋區塊目錄權限，requesterId <requesterId>，requesterRole <requesterRole>
      Then 操作失敗

      Examples:
        | 缺少參數      | requesterId | requesterRole   |
        | requesterId   |             | "ADMINISTRATOR" |
        | requesterRole | "Alice"     |                 |

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 驗證搜尋權限時操作成功

    Example: Administrator 驗證搜尋區塊目錄權限成功
      When 系統驗證搜尋區塊目錄權限，requesterId "Alice"，requesterRole "ADMINISTRATOR"
      Then 操作成功
