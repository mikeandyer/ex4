Feature: ResolveFontFaceAccess

  Background:
    Given 系統中有以下用戶：
      | name  | role        |
      | Alice | ADMIN       |
      | Dave  | CONTRIBUTOR |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- fontFamilyId 對應的父字型家族必須存在

    Example: 父字型家族不存在時操作失敗
      When 系統查詢字型面 "FACE-001" 的存取權限，fontFamilyId "FF-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（狀態）- fontFaceId 對應的字型面必須存在

    Example: 字型面不存在時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統查詢字型面 "FACE-NONEXISTENT" 的存取權限，fontFamilyId "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  Rule: 前置（狀態）- 字型面的 parent 必須匹配 fontFamilyId

    Example: 字型面不屬於指定父字型家族時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 系統中有字型家族 "FF-002"，name "Roboto"，slug "roboto"
      And 字型家族 "FF-002" 下有字型面 "FACE-001"，fontFamily "Roboto" src "https://example.com/roboto.woff2"
      When 系統查詢字型面 "FACE-001" 的存取權限，fontFamilyId "FF-001"
      Then 操作失敗
      And 錯誤訊息應為 "font face not found"

  Rule: 前置（參數）- fontFamilyId 與 fontFaceId 皆須為有效值

    Example: fontFamilyId 與 fontFaceId 皆為無效值時操作失敗
      When 系統查詢字型面 "FACE-NONEXISTENT" 的存取權限，fontFamilyId "FF-NONEXISTENT"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  # ========== 後置條件（Query Command: ReadModel-Then 驗證 Service 輸出） ==========

  Rule: 後置（狀態）- 字型面存在且歸屬正確時回傳完整資料

    Example: 正確歸屬的字型面回傳完整欄位
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      And 字型家族 "FF-001" 下有字型面 "FACE-001"，fontFamily "Open Sans" src "https://example.com/open-sans.woff2" fontStyle "normal" fontWeight "400"
      When 系統查詢字型面 "FACE-001" 的存取權限，fontFamilyId "FF-001"
      Then 操作成功
      And 查詢結果的 id 應為 "FACE-001"
      And 查詢結果的 parent 應為 "FF-001"
      And 查詢結果的 fontFaceSettings.fontFamily 應為 "Open Sans"
      And 查詢結果的 fontFaceSettings.src 應為 "https://example.com/open-sans.woff2"
