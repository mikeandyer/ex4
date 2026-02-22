Feature: CheckDeletePermissions

  Background:
    Given 系統中有以下用戶：
      | name  | role       |
      | Alice | ADMIN      |
      | Bob   | EDITOR     |
      | Eve   | SUBSCRIBER |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- requesterId 必須為已認證用戶

    Example: 匿名請求不得進入本服務
      When 系統驗證刪除字型面權限，requesterId 為匿名，requesterRole "ADMIN"，fontFamilyId "FF-001"，fontFaceId "FACE-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "authentication required"

  Rule: 前置（狀態）- requesterRole 必須為 Administrator

    Example: Editor 無法刪除字型面
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      When 系統驗證刪除字型面權限，requesterId "Bob"，requesterRole "EDITOR"，fontFamilyId "FF-001"，fontFaceId "FACE-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "permission denied"

  Rule: 前置（狀態）- fontFamilyId 對應的父字型家族必須存在

    Example: 父字型家族不存在時操作失敗
      When 系統驗證刪除字型面權限，requesterId "Alice"，requesterRole "ADMIN"，fontFamilyId "FF-NONEXISTENT"，fontFaceId "FACE-001"，force true
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（狀態）- fontFaceId 對應的字型面必須存在且屬於指定父字型家族

    Example: 字型面不存在時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統驗證刪除字型面權限，requesterId "Alice"，requesterRole "ADMIN"，fontFamilyId "FF-001"，fontFaceId "FACE-NONEXISTENT"，force true
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  Rule: 前置（參數）- force 必須為 true

    Example: force 為 false 時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      When 系統驗證刪除字型面權限，requesterId "Alice"，requesterRole "ADMIN"，fontFamilyId "FF-001"，fontFaceId "FACE-001"，force false
      Then 操作失敗
      And 錯誤訊息應為 "font faces do not support trashing"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- Administrator 且 force 為 true 時驗證成功

    Example: Administrator 驗證刪除字型面權限成功
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      When 系統驗證刪除字型面權限，requesterId "Alice"，requesterRole "ADMIN"，fontFamilyId "FF-001"，fontFaceId "FACE-001"，force true
      Then 操作成功
