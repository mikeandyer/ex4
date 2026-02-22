Feature: CheckListRevisionsPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | ADMIN      |
      | Bob   | EDITOR     |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證列出全域樣式修訂版本權限，requesterId 為匿名，requesterRole "ADMIN"，parentId "GS-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法列出全域樣式修訂版本
      When 系統驗證列出全域樣式修訂版本權限，requesterId "Bob"，requesterRole "EDITOR"，parentId "GS-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- parentId 對應的父全域樣式必須存在

    Example: 父全域樣式不存在時操作失敗
      When 系統驗證列出全域樣式修訂版本權限，requesterId "Alice"，requesterRole "ADMIN"，parentId "GS-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  Rule: 前置（參數）- parentId 須為有效的全域樣式 ID

    Example: 無效的 parentId 操作失敗
      When 系統驗證列出全域樣式修訂版本權限，requesterId "Alice"，requesterRole "ADMIN"，parentId "GS-INVALID"
      Then 操作失敗
      And 錯誤訊息應為 "global styles not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 且父全域樣式存在時驗證成功

    Example: Administrator 驗證列出修訂版本權限成功
      Given 系統中有全域樣式 "GS-001"
      When 系統驗證列出全域樣式修訂版本權限，requesterId "Alice"，requesterRole "ADMIN"，parentId "GS-001"
      Then 操作成功
