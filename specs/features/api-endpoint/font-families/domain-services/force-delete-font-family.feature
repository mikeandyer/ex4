Feature: ForceDeleteFontFamily

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 字型家族必須存在

    Example: 字型家族不存在時操作失敗
      When 系統對 FontFamily "FF-NONEXISTENT" 永久刪除
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（參數）- fontFamilyId 須為有效的字型家族 ID

    Example: 無效的 fontFamilyId 操作失敗
      When 系統對 FontFamily "FF-INVALID" 永久刪除
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 字型家族記錄從資料庫中永久刪除

    Example: 刪除後以相同 ID 查詢視為資源不存在
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統對 FontFamily "FF-001" 永久刪除
      Then 操作成功
      And FontFamily "FF-001" 應不存在

  Rule: 後置（狀態）- 所有關聯的子字型面一併永久刪除

    Example: 刪除字型家族後其子字型面一併刪除
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans-normal.woff2"
      And 字型家族 "FF-001" 下有字型面 "FACE-002"，fontFamily "Open Sans" src "https://example.com/open-sans-bold.woff2"
      When 系統對 FontFamily "FF-001" 永久刪除
      Then 操作成功
      And FontFamily "FF-001" 應不存在
      And FontFace "FACE-001" 應不存在
      And FontFace "FACE-002" 應不存在

  Rule: 後置（狀態）- 其他字型家族不受影響

    Example: 刪除一個字型家族不影響其他字型家族
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 系統中有字型家族 "FF-002"，name "Roboto"，slug "roboto"
      When 系統對 FontFamily "FF-001" 永久刪除
      Then 操作成功
      And FontFamily "FF-001" 應不存在
      And FontFamily "FF-002" 應存在
