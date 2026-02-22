Feature: CheckListPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | AUTHOR      |
      | Bob   | EDITOR      |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證查詢區塊類型列表權限，requesterId 為匿名，requesterRole 為匿名
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（參數）- 必要參數必須提供

    Scenario Outline: 缺少 <缺少參數> 時操作失敗
      When 系統驗證查詢區塊類型列表權限，requesterId <requesterId>，requesterRole <requesterRole>
      Then 操作失敗

      Examples:
        | 缺少參數      | requesterId | requesterRole |
        | requesterId   |             | "AUTHOR"      |
        | requesterRole | "Alice"     |               |

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 所有已認證用戶均可查詢區塊類型列表

    Example: Author 驗證查詢權限成功
      When 系統驗證查詢區塊類型列表權限，requesterId "Alice"，requesterRole "AUTHOR"
      Then 操作成功

    Example: Editor 驗證查詢權限成功
      When 系統驗證查詢區塊類型列表權限，requesterId "Bob"，requesterRole "EDITOR"
      Then 操作成功

    Example: Subscriber 驗證查詢權限成功
      When 系統驗證查詢區塊類型列表權限，requesterId "Eve"，requesterRole "SUBSCRIBER"
      Then 操作成功
