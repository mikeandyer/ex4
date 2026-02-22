Feature: CheckListPermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | ADMIN       |
      | Dave  | CONTRIBUTOR |
      | Eve   | SUBSCRIBER  |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證列出字型面權限，requesterId 為匿名，requesterRole "CONTRIBUTOR"，fontFamilyId "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Contributor 以上

    Example: Subscriber 無法列出字型面
      When 系統驗證列出字型面權限，requesterId "Eve"，requesterRole "SUBSCRIBER"，fontFamilyId "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- fontFamilyId 對應的父字型家族必須存在

    Example: 父字型家族不存在時操作失敗
      When 系統驗證列出字型面權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，fontFamilyId "FF-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（參數）- fontFamilyId 須為有效的字型家族 ID

    Example: 無效的 fontFamilyId 操作失敗
      When 系統驗證列出字型面權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，fontFamilyId "FF-INVALID"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Contributor 以上且父字型家族存在時驗證成功

    Example: Contributor 驗證列出字型面權限成功
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統驗證列出字型面權限，requesterId "Dave"，requesterRole "CONTRIBUTOR"，fontFamilyId "FF-001"
      Then 操作成功
