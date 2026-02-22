Feature: ValidateUpdateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- fontFamilyId 對應的字型家族必須存在

    Example: 字型家族不存在時操作失敗
      When 系統驗證更新字型家族輸入，fontFamilyId "FF-NONEXISTENT"，fontFamilySettings name "New Name"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（參數）- slug 為不可變更欄位

    Example: 嘗試變更 slug 時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統驗證更新字型家族輸入，fontFamilyId "FF-001"，fontFamilySettings slug "new-slug"
      Then 操作失敗
      And 錯誤訊息應為 "slug is immutable"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 字型家族存在且未變更 slug 時驗證成功

    Example: 更新 name 驗證成功
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"，fontFamily "'Open Sans', sans-serif"
      When 系統驗證更新字型家族輸入，fontFamilyId "FF-001"，fontFamilySettings name "Open Sans Updated"
      Then 操作成功
