Feature: ForceDeleteFontFace

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- 字型面必須存在且屬於指定父字型家族

    Example: 字型面不存在時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統對 FontFace "FACE-NONEXISTENT" 永久刪除，fontFamilyId "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  Rule: 前置（參數）- fontFamilyId 必須為字型面實際所屬的父字型家族

    Example: 字型面不屬於指定父字型家族時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 系統中有字型家族 "FF-002"，name "Roboto"，slug "roboto"
      And 字型家族 "FF-002" 下有字型面 "FACE-001"，fontFamily "Roboto" src "https://example.com/roboto.woff2"
      When 系統對 FontFace "FACE-001" 永久刪除，fontFamilyId "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  # ========== 後置條件（Write Command: Aggregate-Then 驗證 DB 狀態） ==========

  Rule: 後置（狀態）- 字型面記錄從資料庫中永久刪除

    Example: 刪除後以相同 ID 查詢視為資源不存在
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      When 系統對 FontFace "FACE-001" 永久刪除，fontFamilyId "FF-001"
      Then 操作成功
      And FontFace "FACE-001" 應不存在

  Rule: 後置（狀態）- 字型面的相關中繼資料一併移除

    Example: 刪除後中繼資料一併清除
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      When 系統對 FontFace "FACE-001" 永久刪除，fontFamilyId "FF-001"
      Then 操作成功
      And FontFace "FACE-001" 的中繼資料應不存在

  Rule: 後置（狀態）- 同字型家族下的其他字型面不受影響

    Example: 刪除一個字型面不影響同家族的其他字型面
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans-normal.woff2" fontWeight "400"
      And 字型家族 "FF-001" 下有字型面 "FACE-002"，fontFamily "Open Sans" src "https://example.com/open-sans-bold.woff2" fontWeight "700"
      When 系統對 FontFace "FACE-001" 永久刪除，fontFamilyId "FF-001"
      Then 操作成功
      And FontFace "FACE-001" 應不存在
      And FontFace "FACE-002" 應存在
