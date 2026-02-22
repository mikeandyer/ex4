Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role  |
      | Alice | ADMIN |

  # ========== 前置條件 ==========

  Rule: 前置（狀態）- fontFamilyId 對應的父字型家族必須存在

    Example: 父字型家族不存在時操作失敗
      When 系統驗證建立字型面輸入，fontFamilyId "FF-NONEXISTENT"，fontFaceSettings fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      Then 操作失敗
      And 錯誤訊息應為 "font family not found"

  Rule: 前置（參數）- fontFaceSettings 為必填

    Example: 未提供 fontFaceSettings 時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統驗證建立字型面輸入，fontFamilyId "FF-001"，fontFaceSettings 未提供
      Then 操作失敗
      And 錯誤訊息應為 "font_face_settings is required"

  Rule: 前置（參數）- fontFaceSettings.fontFamily 為必填

    Example: 缺少 fontFamily 時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統驗證建立字型面輸入，fontFamilyId "FF-001"，fontFaceSettings src "https://example.com/open-sans.woff2"
      Then 操作失敗
      And 錯誤訊息應為 "fontFamily is required"

  Rule: 前置（參數）- fontFaceSettings.src 為必填

    Example: 缺少 src 時操作失敗
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統驗證建立字型面輸入，fontFamilyId "FF-001"，fontFaceSettings fontFamily "Open Sans"
      Then 操作失敗
      And 錯誤訊息應為 "src is required"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 必填欄位齊全時驗證成功

    Example: 提供完整必填欄位驗證成功
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統驗證建立字型面輸入，fontFamilyId "FF-001"，fontFaceSettings fontFamily "Open Sans" src "https://example.com/open-sans.woff2"
      Then 操作成功

  Rule: 後置（狀態）- 選填欄位可選擇性提供

    Example: 提供選填欄位 fontStyle 與 fontWeight 驗證成功
      Given 系統中有字型家族 "FF-001"，name "Open Sans"，slug "open-sans"
      When 系統驗證建立字型面輸入，fontFamilyId "FF-001"，fontFaceSettings fontFamily "Open Sans" src "https://example.com/open-sans.woff2" fontStyle "italic" fontWeight "700"
      Then 操作成功
